/**
 * Mobile Builder — Main application logic.
 * Handles navigation, API client, and initialization.
 */

// ── API Client ────────────────────────────────────────────────────────

const API = (() => {
  // Auto-detect server URL
  const BASE_URL =
    localStorage.getItem("bannaa_server") ||
    window.location.origin;

  async function request(method, path, body = null) {
    const opts = {
      method,
      headers: { "Content-Type": "application/json" },
    };
    if (body) {
      opts.body = JSON.stringify(body);
    }

    const res = await fetch(`${BASE_URL}${path}`, opts);

    if (!res.ok) {
      const err = await res.json().catch(() => ({ detail: res.statusText }));
      throw new Error(err.detail || `HTTP ${res.status}`);
    }

    return res.json();
  }

  return {
    get: (path) => request("GET", path),
    post: (path, body) => request("POST", path, body),
    getBaseUrl: () => BASE_URL,
  };
})();

// ── Navigation ────────────────────────────────────────────────────────

const Nav = (() => {
  let currentTab = "terminal";

  function init() {
    document.querySelectorAll("[data-tab]").forEach((btn) => {
      btn.addEventListener("click", () => {
        switchTab(btn.getAttribute("data-tab"));
      });
    });

    // Default tab
    switchTab("terminal");
  }

  function switchTab(tabName) {
    currentTab = tabName;

    // Hide all panels
    document.querySelectorAll(".tab-panel").forEach((panel) => {
      panel.classList.remove("active");
    });

    // Show selected panel
    const panel = document.getElementById(`panel-${tabName}`);
    if (panel) panel.classList.add("active");

    // Update nav buttons
    document.querySelectorAll("[data-tab]").forEach((btn) => {
      btn.classList.toggle("active", btn.getAttribute("data-tab") === tabName);
    });

    // Refresh browser project list when switching to browser tab
    if (tabName === "browser" && typeof Browser !== "undefined") {
      Browser.loadProjectList();
    }

    // Focus input on terminal
    if (tabName === "terminal") {
      const input = document.getElementById("terminal-input");
      if (input) input.focus();
    }
  }

  return { init, switchTab, getCurrent: () => currentTab };
})();

// ── Settings ──────────────────────────────────────────────────────────

const Settings = (() => {
  function init() {
    const langSelect = document.getElementById("settings-lang");
    if (langSelect) {
      langSelect.value = getLang();
      langSelect.addEventListener("change", () => {
        setLanguage(langSelect.value);
      });
    }

    const serverInput = document.getElementById("settings-server");
    if (serverInput) {
      serverInput.value = API.getBaseUrl();
      serverInput.addEventListener("change", () => {
        localStorage.setItem("bannaa_server", serverInput.value);
      });
    }
  }

  return { init };
})();

// ── App Init ──────────────────────────────────────────────────────────

document.addEventListener("DOMContentLoaded", () => {
  initI18n();
  Nav.init();
  Terminal.init();
  Browser.init();
  AI.init();
  Settings.init();

  // Health check
  API.get("/api/health")
    .then((data) => {
      console.log("Server connected:", data);
    })
    .catch((err) => {
      console.warn("Server not reachable:", err.message);
      Terminal.writeLine(
        "⚠️ Cannot connect to server. Check settings.",
        "error"
      );
    });
});
