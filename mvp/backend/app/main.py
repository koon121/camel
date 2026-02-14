import os
import shutil
import subprocess
from pathlib import Path
from typing import List

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from openai import OpenAI
from pydantic import BaseModel

BASE_DIR = Path(__file__).resolve().parent
PROJECT_ROOT = BASE_DIR.parent
TEMPLATE_DIR = PROJECT_ROOT / "react_fastapi"
PROJECTS_DIR = PROJECT_ROOT / "projects"
PROJECTS_DIR.mkdir(exist_ok=True)
_openai_client: OpenAI | None = None

app = FastAPI(title="Mobile Builder API", version="0.1.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class ProjectRequest(BaseModel):
    name: str


class AIRquest(BaseModel):
    project: str | None = None
    content: str
    language: str = "ar"


class CommandResult(BaseModel):
    output: str


def _safe_name(name: str) -> str:
    if not name.isidentifier():
        raise HTTPException(status_code=400, detail="Project name must be alphanumeric/underscore")
    return name


def _project_path(name: str) -> Path:
    return PROJECTS_DIR / name


def _ensure_template_exists():
    if not TEMPLATE_DIR.exists():
        raise HTTPException(status_code=500, detail="Template missing on server")


def _run_compose(project_path: Path, command: List[str]) -> str:
    env = os.environ.copy()
    env.update({
        "COMPOSE_PROJECT_NAME": project_path.name,
    })
    proc = subprocess.run(
        command,
        cwd=project_path,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        timeout=10,
        text=True,
    )
    return proc.stdout


def _ensure_openai() -> OpenAI:
    global _openai_client
    if _openai_client is None:
        api_key = os.environ.get("OPENAI_API_KEY")
        if not api_key:
            raise HTTPException(status_code=500, detail="Missing OpenAI API key")
        _openai_client = OpenAI(api_key=api_key)
    return _openai_client


def _openai_prompt(language: str, prefix: str, content: str) -> str:
    client = _ensure_openai()
    response = client.responses.create(
        model="gpt-4o-mini",
        input=f"{prefix}\n\n{content[:4000]}"
    )
    return response.output[0].content[0].text


@app.post("/projects/create", response_model=CommandResult)
def create_project(req: ProjectRequest):
    _ensure_template_exists()
    name = _safe_name(req.name)
    target = _project_path(name)
    if target.exists():
        raise HTTPException(status_code=400, detail="Project already exists")
    shutil.copytree(TEMPLATE_DIR, target)
    return CommandResult(output=f"Project {name} created")


@app.post("/projects/build", response_model=CommandResult)
def build_project(req: ProjectRequest):
    name = _safe_name(req.name)
    target = _project_path(name)
    if not target.exists():
        raise HTTPException(status_code=404, detail="Project not found")
    output = _run_compose(target, ["docker-compose", "build"])
    return CommandResult(output=output)


@app.post("/projects/run", response_model=CommandResult)
def run_project(req: ProjectRequest):
    name = _safe_name(req.name)
    target = _project_path(name)
    if not target.exists():
        raise HTTPException(status_code=404, detail="Project not found")
    output = _run_compose(target, ["docker-compose", "up", "-d"])
    return CommandResult(output=output)


@app.get("/projects/list", response_model=List[str])
def list_projects():
    return sorted([p.name for p in PROJECTS_DIR.iterdir() if p.is_dir()])


@app.post("/ai/summarize", response_model=CommandResult)
def summarize(req: AIRquest):
    prompt = {
        "ar": "لخّص المحتوى التالي باحترافية:",
        "en": "Summarize the following content:"
    }.get(req.language, "Summarize:")
    output = _openai_prompt(req.language, prompt, req.content)
    return CommandResult(output=output)


@app.post("/ai/generate", response_model=CommandResult)
def generate(req: AIRquest):
    prompt = {
        "ar": "أنشئ كوداً أو شرحاً مفيداً بناءً على:",
        "en": "Generate helpful code or explanation based on:"
    }.get(req.language, "Generate:")
    output = _openai_prompt(req.language, prompt, req.content)
    return CommandResult(output=output)
