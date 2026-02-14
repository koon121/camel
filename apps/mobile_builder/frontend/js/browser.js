/**
 * Browser — Live preview panel using iframe.
 * Shows running project websites.
 */

const Browser = (() => {
  let iframeEl = null;
  let urlInput = null;
  let statusEl = null;
  let currentUrl = "";

  function init() {
    iframeEl = document.getElementById("browser-iframe");
    urlInput = document.getElementById("browser-url");
    statusEl = document.getElementById("browser-status");

    const refreshBtn = document.getElementById("browser-refresh-btn");
    if (refreshBtn) {
      refreshBtn.addEventListener("click", refresh);
    }

    if (urlInput) {
      urlInput.addEventListener("keydown", (e) => {
        if (e.key === "Enter") {
          loadUrl(urlInput.value.trim());
        }
      });
    }

    // Load project list for preview selector
    loadProjectList();
  }

  async function loadProjectList() {
    try {
      const res = await API.get("/api/projects/list");
      const selector = document.getElementById("browser-project-select");
      if (!selector) return;

      selector.innerHTML = `<option value="">${t("browser_select")}</option>`;

      if (res.projects) {
        res.projects.forEach((p) => {
          if (p.status === "running" && p.preview_url) {
            const opt = document.createElement("option");
            opt.value = p.preview_url;
            opt.textContent = `${p.name} (${p.status})`;
            selector.appendChild(opt);
          }
        });
      }

      selector.addEventListener("change", () => {
        if (selector.value) {
          loadUrl(selector.value);
        }
      });
    } catch (err) {
      console.error("Failed to load project list:", err);
    }
  }

  function loadUrl(url) {
    if (!url) return;

    // Ensure URL has protocol
    if (!url.startsWith("http://") && !url.startsWith("https://")) {
      url = "http://" + url;
    }

    currentUrl = url;

    if (urlInput) urlInput.value = url;
    if (statusEl) statusEl.textContent = t("browser_loading");

    if (iframeEl) {
      iframeEl.src = url;
      iframeEl.onload = () => {
        if (statusEl) statusEl.textContent = "";
      };
      iframeEl.onerror = () => {
        if (statusEl) statusEl.textContent = t("error");
      };
    }
  }

  function refresh() {
    if (currentUrl && iframeEl) {
      if (statusEl) statusEl.textContent = t("browser_loading");
      iframeEl.src = "";
      setTimeout(() => {
        iframeEl.src = currentUrl;
      }, 100);
    }
  }

  function getCurrentUrl() {
    return currentUrl;
  }

  return { init, loadUrl, refresh, getCurrentUrl, loadProjectList };
})();
