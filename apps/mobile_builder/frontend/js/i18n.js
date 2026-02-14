/**
 * Internationalization (i18n) — Arabic-first with English support.
 * Handles RTL/LTR switching and all UI translations.
 */

const translations = {
  ar: {
    // Navigation
    nav_terminal: "الطرفية",
    nav_browser: "المتصفح",
    nav_ai: "المساعد",
    nav_settings: "الإعدادات",

    // Terminal
    terminal_title: "الطرفية",
    terminal_placeholder: "اكتب أمراً... (مثال: project create my-app)",
    terminal_welcome:
      "مرحباً بك في بنّاء! 🏗️\n" +
      "اكتب 'help' لعرض الأوامر المتاحة.\n" +
      "─────────────────────────────────",
    terminal_help:
      "الأوامر المتاحة:\n" +
      "  project create <name>  — إنشاء مشروع جديد\n" +
      "  project build <name>   — بناء المشروع\n" +
      "  project run <name>     — تشغيل المشروع\n" +
      "  project stop <name>    — إيقاف المشروع\n" +
      "  project list           — عرض المشاريع\n" +
      "  project delete <name>  — حذف المشروع\n" +
      "  exec <command>         — تنفيذ أمر\n" +
      "  clear                  — مسح الشاشة\n" +
      "  help                   — عرض المساعدة\n" +
      "  lang <ar|en>           — تغيير اللغة",

    // Browser
    browser_title: "معاينة المشروع",
    browser_no_project: "لا يوجد مشروع قيد التشغيل",
    browser_select: "اختر مشروعاً لمعاينته",
    browser_loading: "جاري التحميل...",
    browser_refresh: "تحديث",
    browser_url_placeholder: "رابط المعاينة",

    // AI
    ai_title: "المساعد الذكي — بنّاء",
    ai_placeholder: "اسأل بنّاء... (تلخيص، كتابة كود، شرح)",
    ai_summarize: "تلخيص",
    ai_generate: "كتابة كود",
    ai_explain: "شرح كود",
    ai_welcome:
      "مرحباً! أنا بنّاء 🏗️ مساعدك الذكي.\n" +
      "يمكنني تلخيص المحتوى، كتابة الكود، وشرح البرمجيات.\n" +
      "كيف أقدر أساعدك اليوم؟",

    // Settings
    settings_title: "الإعدادات",
    settings_language: "اللغة",
    settings_theme: "المظهر",
    settings_dark: "داكن",
    settings_light: "فاتح",
    settings_server: "عنوان الخادم",

    // Common
    loading: "جاري التحميل...",
    error: "خطأ",
    success: "تم بنجاح",
    send: "إرسال",
    cancel: "إلغاء",
    close: "إغلاق",
    projects: "المشاريع",
    no_projects: "لا توجد مشاريع بعد",
  },

  en: {
    // Navigation
    nav_terminal: "Terminal",
    nav_browser: "Browser",
    nav_ai: "AI Assistant",
    nav_settings: "Settings",

    // Terminal
    terminal_title: "Terminal",
    terminal_placeholder: "Type a command... (e.g. project create my-app)",
    terminal_welcome:
      "Welcome to Bannaa! 🏗️\n" +
      "Type 'help' to see available commands.\n" +
      "─────────────────────────────────",
    terminal_help:
      "Available commands:\n" +
      "  project create <name>  — Create a new project\n" +
      "  project build <name>   — Build the project\n" +
      "  project run <name>     — Run the project\n" +
      "  project stop <name>    — Stop the project\n" +
      "  project list           — List all projects\n" +
      "  project delete <name>  — Delete a project\n" +
      "  exec <command>         — Execute a command\n" +
      "  clear                  — Clear screen\n" +
      "  help                   — Show help\n" +
      "  lang <ar|en>           — Change language",

    // Browser
    browser_title: "Project Preview",
    browser_no_project: "No project running",
    browser_select: "Select a project to preview",
    browser_loading: "Loading...",
    browser_refresh: "Refresh",
    browser_url_placeholder: "Preview URL",

    // AI
    ai_title: "AI Assistant — Bannaa",
    ai_placeholder: "Ask Bannaa... (summarize, generate code, explain)",
    ai_summarize: "Summarize",
    ai_generate: "Generate Code",
    ai_explain: "Explain Code",
    ai_welcome:
      "Hello! I'm Bannaa 🏗️ your AI assistant.\n" +
      "I can summarize content, write code, and explain software.\n" +
      "How can I help you today?",

    // Settings
    settings_title: "Settings",
    settings_language: "Language",
    settings_theme: "Theme",
    settings_dark: "Dark",
    settings_light: "Light",
    settings_server: "Server URL",

    // Common
    loading: "Loading...",
    error: "Error",
    success: "Success",
    send: "Send",
    cancel: "Cancel",
    close: "Close",
    projects: "Projects",
    no_projects: "No projects yet",
  },
};

let currentLang = "ar";

function setLanguage(lang) {
  currentLang = lang;
  document.documentElement.dir = lang === "ar" ? "rtl" : "ltr";
  document.documentElement.lang = lang;
  localStorage.setItem("bannaa_lang", lang);

  // Update all translatable elements
  document.querySelectorAll("[data-i18n]").forEach((el) => {
    const key = el.getAttribute("data-i18n");
    if (translations[lang][key]) {
      el.textContent = translations[lang][key];
    }
  });

  document.querySelectorAll("[data-i18n-placeholder]").forEach((el) => {
    const key = el.getAttribute("data-i18n-placeholder");
    if (translations[lang][key]) {
      el.placeholder = translations[lang][key];
    }
  });
}

function t(key) {
  return translations[currentLang][key] || key;
}

function getLang() {
  return currentLang;
}

// Initialize from localStorage
function initI18n() {
  const saved = localStorage.getItem("bannaa_lang");
  setLanguage(saved || "ar");
}
