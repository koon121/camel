from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, List, Dict
import docker
import os
import json
import subprocess
import shutil
import uuid
from datetime import datetime
import openai
from pathlib import Path

app = FastAPI(title="Mobile Browser MVP API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Docker client
docker_client = docker.from_env()

# OpenAI setup
openai.api_key = os.getenv("OPENAI_API_KEY", "")

# Projects directory
PROJECTS_DIR = Path("/tmp/projects")
PROJECTS_DIR.mkdir(exist_ok=True)

# Templates directory
TEMPLATES_DIR = Path(__file__).parent.parent / "templates"

# In-memory project store
projects_db = {}


class ProjectCreate(BaseModel):
    name: str
    template: str = "react_fastapi"


class ProjectBuild(BaseModel):
    project_id: str


class ProjectRun(BaseModel):
    project_id: str


class ProjectDelete(BaseModel):
    project_id: str


class AIRequest(BaseModel):
    prompt: str
    context: Optional[str] = None
    language: str = "ar"


class CommandExecute(BaseModel):
    project_id: str
    command: str


# API Endpoints

@app.get("/")
async def root():
    return {"status": "Mobile Browser MVP API Running"}


@app.post("/projects/create")
async def create_project(request: ProjectCreate):
    try:
        project_id = str(uuid.uuid4())
        project_path = PROJECTS_DIR / project_id

        # Copy template
        template_path = TEMPLATES_DIR / request.template
        if not template_path.exists():
            raise HTTPException(status_code=404, detail="Template not found")

        shutil.copytree(template_path, project_path)

        # Store project metadata
        projects_db[project_id] = {
            "id": project_id,
            "name": request.name,
            "template": request.template,
            "path": str(project_path),
            "created_at": datetime.now().isoformat(),
            "status": "created",
            "container_id": None,
            "ports": {}
        }

        return {
            "success": True,
            "project_id": project_id,
            "message": f"Project '{request.name}' created successfully"
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/projects/build")
async def build_project(request: ProjectBuild):
    try:
        if request.project_id not in projects_db:
            raise HTTPException(status_code=404, detail="Project not found")

        project = projects_db[request.project_id]
        project_path = Path(project["path"])

        # Build using docker-compose
        result = subprocess.run(
            ["docker-compose", "build"],
            cwd=project_path,
            capture_output=True,
            text=True,
            timeout=300
        )

        if result.returncode == 0:
            project["status"] = "built"
            return {
                "success": True,
                "message": "Build successful",
                "output": result.stdout
            }
        else:
            return {
                "success": False,
                "message": "Build failed",
                "output": result.stderr
            }
    except subprocess.TimeoutExpired:
        raise HTTPException(status_code=408, detail="Build timeout")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/projects/run")
async def run_project(request: ProjectRun):
    try:
        if request.project_id not in projects_db:
            raise HTTPException(status_code=404, detail="Project not found")

        project = projects_db[request.project_id]
        project_path = Path(project["path"])

        # Run using docker-compose
        result = subprocess.run(
            ["docker-compose", "up", "-d"],
            cwd=project_path,
            capture_output=True,
            text=True,
            timeout=60
        )

        if result.returncode == 0:
            project["status"] = "running"

            # Get container info and ports
            ps_result = subprocess.run(
                ["docker-compose", "ps", "--format", "json"],
                cwd=project_path,
                capture_output=True,
                text=True
            )

            ports = {}
            if ps_result.returncode == 0:
                try:
                    containers = json.loads(ps_result.stdout)
                    if isinstance(containers, dict):
                        containers = [containers]
                    for container in containers:
                        if "Publishers" in container:
                            for pub in container["Publishers"]:
                                if "PublishedPort" in pub:
                                    ports[container["Service"]] = pub["PublishedPort"]
                except:
                    pass

            project["ports"] = ports

            return {
                "success": True,
                "message": "Project running",
                "output": result.stdout,
                "ports": ports
            }
        else:
            return {
                "success": False,
                "message": "Failed to run",
                "output": result.stderr
            }
    except subprocess.TimeoutExpired:
        raise HTTPException(status_code=408, detail="Run timeout")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/projects/list")
async def list_projects():
    return {
        "success": True,
        "projects": list(projects_db.values())
    }


@app.post("/projects/delete")
async def delete_project(request: ProjectDelete):
    try:
        if request.project_id not in projects_db:
            raise HTTPException(status_code=404, detail="Project not found")

        project = projects_db[request.project_id]
        project_path = Path(project["path"])

        # Stop containers
        subprocess.run(
            ["docker-compose", "down"],
            cwd=project_path,
            capture_output=True,
            timeout=30
        )

        # Remove project directory
        shutil.rmtree(project_path, ignore_errors=True)

        # Remove from database
        del projects_db[request.project_id]

        return {
            "success": True,
            "message": "Project deleted"
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/projects/stop")
async def stop_project(request: ProjectRun):
    try:
        if request.project_id not in projects_db:
            raise HTTPException(status_code=404, detail="Project not found")

        project = projects_db[request.project_id]
        project_path = Path(project["path"])

        result = subprocess.run(
            ["docker-compose", "down"],
            cwd=project_path,
            capture_output=True,
            text=True,
            timeout=30
        )

        project["status"] = "stopped"

        return {
            "success": True,
            "message": "Project stopped",
            "output": result.stdout
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/ai/summarize")
async def ai_summarize(request: AIRequest):
    try:
        if not openai.api_key:
            raise HTTPException(status_code=500, detail="OpenAI API key not configured")

        system_prompt = "أنت مساعد ذكي متخصص في تلخيص المحتوى." if request.language == "ar" else "You are an AI assistant specialized in summarizing content."

        response = openai.chat.completions.create(
            model="gpt-4",
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": f"Summarize this: {request.prompt}"}
            ],
            max_tokens=500
        )

        return {
            "success": True,
            "result": response.choices[0].message.content
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/ai/generate")
async def ai_generate(request: AIRequest):
    try:
        if not openai.api_key:
            raise HTTPException(status_code=500, detail="OpenAI API key not configured")

        system_prompt = "أنت مساعد برمجة ذكي. اكتب كود نظيف واحترافي." if request.language == "ar" else "You are an AI coding assistant. Write clean, professional code."

        prompt_text = request.prompt
        if request.context:
            prompt_text = f"Context: {request.context}\n\nRequest: {request.prompt}"

        response = openai.chat.completions.create(
            model="gpt-4",
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": prompt_text}
            ],
            max_tokens=1000
        )

        return {
            "success": True,
            "result": response.choices[0].message.content
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/ai/explain")
async def ai_explain(request: AIRequest):
    try:
        if not openai.api_key:
            raise HTTPException(status_code=500, detail="OpenAI API key not configured")

        system_prompt = "أنت مساعد برمجة ذكي. اشرح الكود بطريقة واضحة ومفصلة." if request.language == "ar" else "You are an AI coding assistant. Explain code clearly and in detail."

        response = openai.chat.completions.create(
            model="gpt-4",
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": f"Explain this code: {request.prompt}"}
            ],
            max_tokens=800
        )

        return {
            "success": True,
            "result": response.choices[0].message.content
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/execute")
async def execute_command(request: CommandExecute):
    try:
        if request.project_id not in projects_db:
            raise HTTPException(status_code=404, detail="Project not found")

        project = projects_db[request.project_id]
        project_path = Path(project["path"])

        # Execute command in project context
        result = subprocess.run(
            request.command,
            shell=True,
            cwd=project_path,
            capture_output=True,
            text=True,
            timeout=10
        )

        return {
            "success": result.returncode == 0,
            "stdout": result.stdout,
            "stderr": result.stderr,
            "returncode": result.returncode
        }
    except subprocess.TimeoutExpired:
        raise HTTPException(status_code=408, detail="Command timeout")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
