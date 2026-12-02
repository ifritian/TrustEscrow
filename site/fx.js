/* Visual behaviour only: the deposit ring and the hover spotlight. No data, no wallet. */
(function () {
  "use strict";
  var reduce = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* ---- deposit ring: cycles 0..9 finished deals; deposit = 100 - 10 * deals ---- */
  var orb = document.getElementById("orb");
  if (orb) {
    var segs = orb.querySelectorAll(".seg");
    var num = document.getElementById("o-num"), cap = document.getElementById("o-cap");
    var n = 0, shown = 100, tw = null, timer = null, hover = false;

    function caption(k) {
      if (k === 0) return "a brand-new worker";
      if (k === 9) return "after 9 or more finished deals";
      return "after " + k + " finished " + (k === 1 ? "deal" : "deals");
    }
    function tween(to) {
      if (tw) cancelAnimationFrame(tw);
      if (reduce) { shown = to; num.textContent = to; return; }
      var from = shown, t0 = null, dur = 520;
      (function step(ts) {
        if (t0 === null) t0 = ts;
        var p = Math.min(1, (ts - t0) / dur), e = 1 - Math.pow(1 - p, 3);
        shown = from + (to - from) * e;
        num.textContent = Math.round(shown);
        if (p < 1) tw = requestAnimationFrame(step);
      })(performance.now());
    }
    function render() {
      var deposit = 100 - 10 * n, lit = deposit / 10;
      segs.forEach(function (s, i) {
        s.classList.toggle("on", i < lit);
        s.classList.toggle("edge", i === lit - 1);
      });
      tween(deposit);
      cap.textContent = caption(n);
    }
    function next() { n = (n + 1) % 10; render(); }
    function start() {
      if (reduce || timer) return;
      timer = setInterval(function () { if (!hover && !document.hidden) next(); }, 1600);
    }
    orb.addEventListener("click", function () { next(); });
    orb.addEventListener("pointerenter", function () { hover = true; });
    orb.addEventListener("pointerleave", function () { hover = false; });
    orb.addEventListener("focus", function () { hover = true; });
    orb.addEventListener("blur", function () { hover = false; });
    n = reduce ? 3 : 0;
    render();
    setTimeout(start, 1400);
  }

  /* ---- spotlight that follows the pointer on panels ---- */
  if (!reduce) {
    document.addEventListener("pointermove", function (e) {
      var p = e.target.closest && e.target.closest(".panel");
      if (!p) return;
      var r = p.getBoundingClientRect();
      p.style.setProperty("--mx", (e.clientX - r.left) + "px");
      p.style.setProperty("--my", (e.clientY - r.top) + "px");
    }, { passive: true });
  }
})();
