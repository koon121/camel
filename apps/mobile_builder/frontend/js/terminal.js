/**
 * Terminal — Command interface for project management.
 * Supports command history, stdout/stderr display, dark theme.
 */

const Terminal = (() => {
  let outputEl = null;
  let inputEl = null;
  let history = [];
  let historyIndex = -1;

  function init() {
    outputEl = document.getElementById("terminal-output");
    inputEl = document.getElementById("terminal-input");

    if (!outputEl || !inputEl) return;

    // Welcome message
    writeLine(t("terminal_welcome"), "info");

    // Key handlers
    inputEl.addEventListener("keydown", handleKey);
  }

  function handleKey(e) {
    if (e.key === "Enter") {
      e.preventDefault();
      const cmd = inputEl.value.trim();
      if (!cmd) return;

      history.push(cmd);
      historyIndex = history.length;
      inputEl.value = "";

      writeLine(`$ ${cmd}`, "command");
      processCommand(cmd);
    } else if (e.key === "ArrowUp") {
      e.preventDefault();
      if (historyIndex > 0) {
        historyIndex--;
        inputEl.value = history[historyIndex];
      }
    } else if (e.key === "ArrowDown") {
      e.preventDefault();
      if (historyIndex < history.length - 1) {
        historyIndex++;
        inputEl.value = history[historyIndex];
      } else {
        historyIndex = history.length;
        inputEl.value = "";
      }
    }
  }

  async function processCommand(cmd) {
    const parts = cmd.split(/\s+/);
    const base = parts[0].toLowerCase();

    switch (base) {
      case "help":
        writeLine(t("terminal_help"), "info");
        break;

      case "clear":
        outputEl.innerHTML = "";
        break;

      case "lang":
        if (parts[1] === "ar" || parts[1] === "en") {
          setLanguage(parts[1]);
          writeLine(
            parts[1] === "ar" ? "تم تغيير اللغة إلى العربية" : "Language changed to English",
            "success"
          );
        } else {
          writeLine("Usage: lang <ar|en>", "error");
        }
        break;

      case "project":
        await handleProjectCommand(parts.slice(1));
        break;

      case "exec":
        await handleExecCommand(parts.slice(1).join(" "));
        break;

      default:
        writeLine(`Unknown command: ${base}. Type 'help' for commands.`, "error");
    }

    scrollToBottom();
  }

  async function handleProjectCommand(args) {
    const action = args[0];
    const name = args[1];

    if (!action) {
      writeLine("Usage: project <create|build|run|stop|list|delete> [name]", "error");
      return;
    }

    try {
      switch (action) {
        case "create":
          if (!name) {
            writeLine("Usage: project create <name>", "error");
            return;
          }
          writeLine("Creating project...", "info");
          const createRes = await API.post("/api/projects/create", {
            name: name,
            template: "react_fastapi",
          });
          if (createRes.success) {
            writeLine(`✓ Project '${name}' created`, "success");
            if (createRes.project) {
              writeLine(
                `  Ports: frontend=${createRes.project.frontend_port}, backend=${createRes.project.backend_port}`,
                "info"
              );
            }
          } else {
            writeLine(`✗ ${createRes.message}`, "error");
          }
          break;

        case "build":
          if (!name) {
            writeLine("Usage: project build <name>", "error");
            return;
          }
          writeLine("Building project (this may take a while)...", "info");
          const buildRes = await API.post("/api/projects/build", { name });
          if (buildRes.success) {
            writeLine(`✓ Project '${name}' built successfully`, "success");
          } else {
            writeLine(`✗ Build failed: ${buildRes.message}`, "error");
            if (buildRes.stderr) writeLine(buildRes.stderr, "error");
          }
          break;

        case "run":
          if (!name) {
            writeLine("Usage: project run <name>", "error");
            return;
          }
          writeLine("Starting project...", "info");
          const runRes = await API.post("/api/projects/run", { name });
          if (runRes.success) {
            writeLine(`✓ Project '${name}' is running`, "success");
            if (runRes.data && runRes.data.preview_url) {
              writeLine(`  Preview: ${runRes.data.preview_url}`, "info");
              Browser.loadUrl(runRes.data.preview_url);
            }
          } else {
            writeLine(`✗ Failed to run: ${runRes.message}`, "error");
            if (runRes.stderr) writeLine(runRes.stderr, "error");
          }
          break;

        case "stop":
          if (!name) {
            writeLine("Usage: project stop <name>", "error");
            return;
          }
          writeLine("Stopping project...", "info");
          const stopRes = await API.post("/api/projects/stop", { name });
          if (stopRes.success) {
            writeLine(`✓ Project '${name}' stopped`, "success");
          } else {
            writeLine(`✗ ${stopRes.message}`, "error");
          }
          break;

        case "list":
          writeLine("Fetching projects...", "info");
          const listRes = await API.get("/api/projects/list");
          if (listRes.projects && listRes.projects.length > 0) {
            writeLine(`Found ${listRes.total} project(s):`, "info");
            listRes.projects.forEach((p) => {
              const status =
                p.status === "running"
                  ? "🟢"
                  : p.status === "error"
                  ? "🔴"
                  : "⚪";
              writeLine(
                `  ${status} ${p.name} [${p.status}] — ${p.template}`,
                "info"
              );
            });
          } else {
            writeLine(t("no_projects"), "info");
          }
          break;

        case "delete":
          if (!name) {
            writeLine("Usage: project delete <name>", "error");
            return;
          }
          writeLine(`Deleting project '${name}'...`, "info");
          const delRes = await API.post("/api/projects/delete", { name });
          if (delRes.success) {
            writeLine(`✓ Project '${name}' deleted`, "success");
          } else {
            writeLine(`✗ ${delRes.message}`, "error");
          }
          break;

        default:
          writeLine(`Unknown project action: ${action}`, "error");
      }
    } catch (err) {
      writeLine(`✗ Error: ${err.message}`, "error");
    }
  }

  async function handleExecCommand(command) {
    if (!command) {
      writeLine("Usage: exec <command>", "error");
      return;
    }

    try {
      writeLine(`Executing: ${command}`, "info");
      const res = await API.post("/api/projects/exec", { command });
      if (res.stdout) writeLine(res.stdout, "stdout");
      if (res.stderr) writeLine(res.stderr, "error");
      if (!res.stdout && !res.stderr) {
        writeLine(res.success ? "Done." : "Command failed.", res.success ? "info" : "error");
      }
    } catch (err) {
      writeLine(`✗ Error: ${err.message}`, "error");
    }
  }

  function writeLine(text, type = "info") {
    if (!outputEl) return;
    const line = document.createElement("div");
    line.className = `terminal-line terminal-${type}`;
    line.textContent = text;
    outputEl.appendChild(line);
    scrollToBottom();
  }

  function scrollToBottom() {
    if (outputEl) {
      outputEl.scrollTop = outputEl.scrollHeight;
    }
  }

  return { init, writeLine, processCommand };
})();
