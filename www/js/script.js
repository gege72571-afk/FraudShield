/* FraudShield frontend enhancements — dependency-free. */
(function () {
  "use strict";
  function markActivePage() {
    var active = document.querySelector(".sidebar-menu > li.active > a");
    var page = active ? (active.getAttribute("href") || "").replace(/^#/, "") : "";
    document.body.setAttribute("data-fraudshield-page", page || "overview");
  }
  function secureExternalLinks() {
    document.querySelectorAll('a[target="_blank"]').forEach(function (link) {
      var rel = (link.getAttribute("rel") || "").split(/\s+/).filter(Boolean);
      ["noopener", "noreferrer"].forEach(function (value) {
        if (rel.indexOf(value) === -1) rel.push(value);
      });
      link.setAttribute("rel", rel.join(" "));
    });
  }
  function init() {
    markActivePage();
    secureExternalLinks();
    var sidebar = document.querySelector(".sidebar-menu");
    if (sidebar && window.MutationObserver) {
      new MutationObserver(markActivePage).observe(sidebar, {
        subtree: true, attributes: true, attributeFilter: ["class"]
      });
    }
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init, { once: true });
  } else { init(); }
})();
