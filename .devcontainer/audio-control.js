(() => {
  "use strict";
  const addAudioButton = () => {
    if (document.getElementById("linux-desktop-audio-link")) return;
    const host = window.location.hostname;
    let audioUrl;
    if (host.includes("-6080.")) {
      audioUrl = window.location.protocol + "//" + host.replace("-6080.", "-6090.") + "/";
    } else {
      audioUrl = window.location.protocol + "//" + host + ":6090/";
    }
    const link = document.createElement("a");
    link.id = "linux-desktop-audio-link";
    link.href = audioUrl;
    link.target = "_blank";
    link.rel = "noopener noreferrer";
    link.textContent = "Enable Audio";
    Object.assign(link.style, {
      position: "fixed",
      right: "16px",
      bottom: "16px",
      zIndex: "2147483000",
      display: "block",
      padding: "11px 16px",
      borderRadius: "12px",
      background: "#55dda5",
      color: "#07140f",
      font: "600 14px system-ui, sans-serif",
      textDecoration: "none",
      boxShadow: "0 4px 18px rgba(0,0,0,.35)",
    });
    document.body.appendChild(link);
  };
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", addAudioButton, { once: true });
  } else {
    addAudioButton();
  }
})();
