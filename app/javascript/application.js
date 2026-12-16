// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails";

function enableRichTextEditors() {
  document.querySelectorAll("textarea:not([data-rich-text-disabled])").forEach((textarea, index) => {
    if (!textarea.id) textarea.id = `rich-text-editor-${Date.now()}-${index}`

    const controllers = new Set((textarea.dataset.controller || "").split(" ").filter(Boolean))
    controllers.add("rich-text-editor")
    textarea.dataset.controller = [...controllers].join(" ")
  })
}

import "controllers";
import "@popperjs/core";
import "bootstrap";
import "trix";
import "@rails/actiontext";

function initializeTooltips() {
  const Tooltip = window.bootstrap?.Tooltip;
  if (!Tooltip) return;

  document.querySelectorAll('[data-bs-toggle="tooltip"]').forEach((el) => {
    Tooltip.getInstance(el)?.dispose();
    new Tooltip(el);
  });
}

function disposeTooltips() {
  const Tooltip = window.bootstrap?.Tooltip;
  if (!Tooltip) return;

  document.querySelectorAll('[data-bs-toggle="tooltip"]').forEach((el) => {
    Tooltip.getInstance(el)?.dispose();
  });
}

document.addEventListener("turbo:load", initializeTooltips);
document.addEventListener("turbo:frame-load", initializeTooltips);
document.addEventListener("DOMContentLoaded", initializeTooltips);
document.addEventListener("turbo:before-cache", disposeTooltips);

function initializePanelShell() {
  const shell = document.querySelector("[data-panel-shell]");
  if (!shell || shell.dataset.initialized === "true") return;

  shell.dataset.initialized = "true";
  const isMobile = () => window.matchMedia("(max-width: 991.98px)").matches;

  const closeSidebar = () => {
    shell.classList.remove("is-sidebar-open");
    document.body.classList.remove("has-sidebar-open");
  };

  const toggleSidebar = () => {
    if (isMobile()) {
      shell.classList.toggle("is-sidebar-open");
      document.body.classList.toggle("has-sidebar-open", shell.classList.contains("is-sidebar-open"));
      return;
    }

    shell.classList.toggle("is-sidebar-collapsed");
    try {
      window.localStorage.setItem("speck-sidebar-collapsed", shell.classList.contains("is-sidebar-collapsed") ? "true" : "false");
    } catch (_error) {
      // The interface remains functional when local storage is unavailable.
    }
  };

  if (!isMobile()) {
    try {
      shell.classList.toggle("is-sidebar-collapsed", window.localStorage.getItem("speck-sidebar-collapsed") === "true");
    } catch (_error) {
      // Use the expanded desktop sidebar as the default.
    }
  }

  shell.querySelectorAll("[data-sidebar-toggle]").forEach((button) => {
    button.addEventListener("click", toggleSidebar);
  });

  shell.querySelectorAll("[data-sidebar-close]").forEach((button) => {
    button.addEventListener("click", closeSidebar);
  });

  shell.querySelectorAll("[data-panel-nav-toggle]").forEach((button) => {
    button.addEventListener("click", () => {
      const group = button.closest(".sidebar-group");
      const willOpen = !group.classList.contains("is-open");

      group.classList.toggle("is-open", willOpen);
      button.setAttribute("aria-expanded", willOpen ? "true" : "false");
    });
  });

  shell.querySelectorAll(".sidebar-sublink, .sidebar-link").forEach((link) => {
    link.addEventListener("click", () => {
      if (isMobile()) closeSidebar();
    });
  });

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") closeSidebar();
  });

  window.addEventListener("resize", () => {
    if (!isMobile()) closeSidebar();
  });
}

document.addEventListener("turbo:load", initializePanelShell);
document.addEventListener("DOMContentLoaded", initializePanelShell);
document.addEventListener("turbo:load", enableRichTextEditors);
document.addEventListener("turbo:frame-load", enableRichTextEditors);
document.addEventListener("DOMContentLoaded", enableRichTextEditors);

function scrollToHashTarget() {
  if (!window.location.hash) return;

  const target = document.querySelector(window.location.hash);
  target?.scrollIntoView({ block: "start" });
}

document.addEventListener("turbo:load", scrollToHashTarget);
document.addEventListener("DOMContentLoaded", scrollToHashTarget);
