// dark-mode.js - the dark mode button (about 10 lines). The only other script is
// the page view counter at the top of each page.
// The website works without it; it only adds the moon / sun button.
// localStorage = a tiny memory in the browser, so the choice stays
// the same when you open another page or come back later.

// 1. When a page opens: if dark mode was chosen before, switch it on.
if (localStorage.getItem("mode") == "dark") {
    document.body.classList.add("dark");
}

// 2. When the moon / sun button is clicked: switch the mode and remember it.
function switchMode() {
    document.body.classList.toggle("dark");      // adds class="dark" to <body>, or removes it

    if (document.body.classList.contains("dark")) {
        localStorage.setItem("mode", "dark");
    } else {
        localStorage.setItem("mode", "light");
    }
}
