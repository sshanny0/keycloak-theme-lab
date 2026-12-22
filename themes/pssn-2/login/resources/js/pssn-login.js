document.querySelector(".pssn-toast__close")?.addEventListener("click", (event) => {
  event.currentTarget.closest(".pssn-toast").remove();
});
