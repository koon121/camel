/**
 * AI Assistant — Chat interface for Bannaa AI.
 * Supports summarization, code generation, and code explanation.
 */

const AI = (() => {
  let chatOutput = null;
  let chatInput = null;
  let modeSelect = null;

  function init() {
    chatOutput = document.getElementById("ai-output");
    chatInput = document.getElementById("ai-input");
    modeSelect = document.getElementById("ai-mode");

    if (!chatOutput || !chatInput) return;

    // Welcome message
    addMessage("assistant", t("ai_welcome"));

    // Send button
    const sendBtn = document.getElementById("ai-send-btn");
    if (sendBtn) {
      sendBtn.addEventListener("click", sendMessage);
    }

    // Enter to send
    chatInput.addEventListener("keydown", (e) => {
      if (e.key === "Enter" && !e.shiftKey) {
        e.preventDefault();
        sendMessage();
      }
    });
  }

  async function sendMessage() {
    const text = chatInput.value.trim();
    if (!text) return;

    const mode = modeSelect ? modeSelect.value : "generate";
    chatInput.value = "";

    addMessage("user", text);
    addMessage("assistant", t("loading"), "loading");

    try {
      let endpoint, body;

      switch (mode) {
        case "summarize":
          endpoint = "/api/ai/summarize";
          body = { content: text, language: getLang() };
          break;
        case "explain":
          endpoint = "/api/ai/explain";
          body = { code: text, language: getLang() };
          break;
        case "generate":
        default:
          endpoint = "/api/ai/generate";
          body = { prompt: text, language: getLang(), file_type: "python" };
          break;
      }

      const res = await API.post(endpoint, body);

      // Remove loading message
      removeLoading();

      if (res.success) {
        addMessage("assistant", res.result);
      } else {
        addMessage("assistant", `⚠️ ${res.result}`, "error");
      }
    } catch (err) {
      removeLoading();
      addMessage("assistant", `⚠️ ${err.message}`, "error");
    }

    scrollToBottom();
  }

  function addMessage(role, text, className = "") {
    if (!chatOutput) return;

    const msg = document.createElement("div");
    msg.className = `ai-message ai-${role} ${className}`;

    // Format code blocks
    const formatted = formatMessage(text);
    msg.innerHTML = formatted;

    chatOutput.appendChild(msg);
    scrollToBottom();
  }

  function formatMessage(text) {
    // Simple markdown-like formatting for code blocks
    let html = escapeHtml(text);

    // Code blocks ```...```
    html = html.replace(
      /```(\w*)\n([\s\S]*?)```/g,
      '<pre class="ai-code"><code>$2</code></pre>'
    );

    // Inline code `...`
    html = html.replace(/`([^`]+)`/g, '<code class="ai-inline-code">$1</code>');

    // Bold **...**
    html = html.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");

    // Line breaks
    html = html.replace(/\n/g, "<br>");

    return html;
  }

  function escapeHtml(text) {
    const div = document.createElement("div");
    div.textContent = text;
    return div.innerHTML;
  }

  function removeLoading() {
    if (!chatOutput) return;
    const loading = chatOutput.querySelector(".loading");
    if (loading) loading.remove();
  }

  function scrollToBottom() {
    if (chatOutput) {
      chatOutput.scrollTop = chatOutput.scrollHeight;
    }
  }

  return { init, sendMessage, addMessage };
})();
