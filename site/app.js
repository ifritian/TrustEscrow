/* TrustEscrow · Partner check — read-only front end, talks straight to BNB Chain. */
(function () {
  "use strict";

  var CFG = {
    chainId: 56,
    escrow: "0x53C15Ae8d044f25efeEc1b010779F85243eF66ee",
    agentId: "0x60B9262456dE011F7d15a54CdD8c48bAaa8B022F",
    decimals: 18,
    maxScan: 300,
    rpcs: [
      "https://bsc-dataseed.bnbchain.org",
      "https://bsc-dataseed1.defibit.io",
      "https://bsc-rpc.publicnode.com",
      "https://bsc.drpc.org"
    ]
  };

  var ESCROW_ABI = [
    "function orderCount() view returns (uint256)",
    "function minRepAmount() view returns (uint256)",
    "function hasAgentId(address) view returns (bool)",
    "function levelOf(address) view returns (uint256)",
    "function reputationOf(address) view returns (uint32 completed, uint32 failed, uint256 volume, uint256 stakeBps)",
    "function getOrder(uint256) view returns (tuple(address client, address worker, uint8 status, uint256 amount, uint256 stake, uint64 deadline, uint64 reviewPeriod, uint64 reviewEnds, uint64 disputedAt, bytes32 deliveryHash))"
  ];
  var AGENT_ABI = [
    "function handleOf(address) view returns (string)",
    "function ownerOfHandle(string) view returns (address)"
  ];

  var STATUS = ["None", "Created", "Waiting for worker", "Review", "Disputed", "Completed", "Failed", "Cancelled", "Refunded (no verdict)"];
  var STATUS_COLOR = [null, "var(--muted)", "var(--gold-dim)", "var(--gold-dim)", "var(--text)", "var(--gold)", "var(--text)", "var(--muted)", "var(--muted)"];
  var STATUS_MARK = { 5: "\u2713 ", 6: "\u2715 ", 4: "! " };

  var $ = function (id) { return document.getElementById(id); };
  var handleCache = {};

  /* ---------- tiny safe DOM helper (chain data is untrusted: never innerHTML) ---------- */
  function h(tag, attrs) {
    var el = document.createElement(tag);
    if (attrs) Object.keys(attrs).forEach(function (k) {
      if (k === "class") el.className = attrs[k];
      else if (k === "style") el.setAttribute("style", attrs[k]);
      else el.setAttribute(k, attrs[k]);
    });
    for (var i = 2; i < arguments.length; i++) {
      var c = arguments[i];
      if (c == null || c === false) continue;
      el.appendChild(typeof c === "string" || typeof c === "number" ? document.createTextNode(String(c)) : c);
    }
    return el;
  }

  /* ---------- chain access with RPC fallback ---------- */
  function makeCtx(url) {
    var provider = new ethers.JsonRpcProvider(url, CFG.chainId, { staticNetwork: true });
    return {
      url: url,
      escrow: new ethers.Contract(CFG.escrow, ESCROW_ABI, provider),
      agent: new ethers.Contract(CFG.agentId, AGENT_ABI, provider)
    };
  }

  async function withRpc(fn) {
    var lastErr;
    for (var i = 0; i < CFG.rpcs.length; i++) {
      try { return await fn(makeCtx(CFG.rpcs[i])); }
      catch (e) { lastErr = e; }
    }
    throw lastErr || new Error("All RPC endpoints failed");
  }

  async function handleOf(ctx, addr) {
    var key = addr.toLowerCase();
    if (key in handleCache) return handleCache[key];
    var v = "";
    try { v = await ctx.agent.handleOf(addr); } catch (e) { v = ""; }
    handleCache[key] = v || "";
    return handleCache[key];
  }

  async function fetchOrders(ctx) {
    var n = Number(await ctx.escrow.orderCount());
    var from = Math.max(1, n - CFG.maxScan + 1);
    var ids = [];
    for (var i = from; i <= n; i++) ids.push(i);
    var res = await Promise.all(ids.map(function (id) {
      return ctx.escrow.getOrder(id).then(function (o) {
        return { id: id, client: o.client, worker: o.worker, status: Number(o.status), amount: o.amount, stake: o.stake, deadline: Number(o.deadline) };
      });
    }));
    return { count: n, orders: res };
  }

  function normNames(q) {
    var s = q.trim().replace(/^@/, "").toLowerCase();
    var base = s.replace(/\.ai$/, "");
    return Array.from(new Set([s, base, base + ".ai"]));
  }

  async function resolveQuery(ctx, q, ordersBox) {
    if (ethers.isAddress(q.trim())) return ethers.getAddress(q.trim());
    var names = normNames(q);
    // 1) direct lookup on the Agent ID contract, if it exposes it
    for (var i = 0; i < names.length; i++) {
      try {
        var a = await ctx.agent.ownerOfHandle(names[i]);
        if (a && a !== ethers.ZeroAddress) return ethers.getAddress(a);
      } catch (e) { /* function may not exist: fall through */ }
    }
    // 2) fall back to names of people that appear in TrustEscrow deals
    var seen = {};
    ordersBox.orders.forEach(function (o) { seen[o.client] = 1; seen[o.worker] = 1; });
    var addrs = Object.keys(seen);
    for (var j = 0; j < addrs.length; j++) {
      var hnd = (await handleOf(ctx, addrs[j])).toLowerCase();
      if (hnd && names.indexOf(hnd) !== -1) return addrs[j];
    }
    return null;
  }

  /* ---------- formatting ---------- */
  function fmtUsd(v) {
    var n = Number(ethers.formatUnits(v, CFG.decimals));
    return n.toLocaleString("en-US", { maximumFractionDigits: 2 });
  }
  function short(a) { return a.slice(0, 6) + "…" + a.slice(-4); }
  function band(bps) {
    if (bps >= 9000) return { name: "New", c: "var(--muted)" };
    if (bps >= 7000) return { name: "Building", c: "var(--gold-dim)" };
    if (bps >= 4000) return { name: "Trusted", c: "var(--gold)" };
    return { name: "Proven", c: "var(--cream)" };
  }
  function bscAddr(a) { return "https://bscscan.com/address/" + a; }

  /* ---------- rendering ---------- */
  function renderRisk(bps) {
    var cur = Math.round(bps / 1000); // 10..1
    var colors = ["var(--muted)", "var(--muted)", "var(--gold-dim)", "var(--gold-dim)", "var(--gold)", "var(--gold)", "var(--gold)", "var(--cream)", "var(--cream)", "var(--cream)"];
    var row = h("div", { class: "row" });
    for (var i = 0; i < 10; i++) {
      var pct = 10 - i; // segment i represents (100 - i*10)%; index 0 => 100%
      var level = 10 - i;
      var on = level >= cur; // segments from 100% down to the current deposit
      row.appendChild(h("span", { class: "seg" + (on ? " on" : "") + (level === cur ? " cur" : ""), style: "--c:" + colors[i], title: (level * 10) + "%" }));
    }
    return h("div", { class: "risk" }, row, h("div", { class: "lbls" }, h("span", null, "100% deposit"), h("span", null, "10% deposit")));
  }

  function renderOrders(addr, orders, handles) {
    var mine = orders.filter(function (o) { return o.client === addr || o.worker === addr; }).reverse().slice(0, 20);
    if (!mine.length) return h("p", { class: "empty" }, "No deals with this wallet yet.");
    var head = h("tr", null, h("th", null, "#"), h("th", null, "Role"), h("th", null, "Counterparty"), h("th", null, "Amount"), h("th", null, "Status"));
    var body = h("tbody");
    mine.forEach(function (o) {
      var asWorker = o.worker === addr;
      var other = asWorker ? o.client : o.worker;
      var nm = handles[other.toLowerCase()];
      body.appendChild(h("tr", null,
        h("td", { class: "m" }, o.id),
        h("td", null, asWorker ? "Worker" : "Client"),
        h("td", null, nm ? nm + " · " : "", h("a", { href: bscAddr(other), target: "_blank", rel: "noopener", class: "m" }, short(other))),
        h("td", null, fmtUsd(o.amount) + " USDT"),
        h("td", { class: "st", style: "color:" + (STATUS_COLOR[o.status] || "inherit") }, (STATUS_MARK[o.status] || "") + (STATUS[o.status] || "?"))
      ));
    });
    return h("div", { class: "tbl" }, h("table", null, h("thead", null, head), body));
  }

  function renderProfile(p) {
    var b = band(p.stakeBps);
    var depositPct = p.stakeBps / 100;
    var card = h("div", { class: "card" },
      h("div", { class: "who" },
        h("h2", null, p.handle || "Wallet"),
        h("span", { class: "badge", style: "--c:" + b.c }, b.name),
        p.hasId ? h("span", { class: "badge", style: "--c:var(--gold)" }, "Agent ID ✓") : h("span", { class: "badge", style: "--c:var(--muted)" }, "No Agent ID")
      ),
      h("div", { class: "addr" }, h("a", { href: bscAddr(p.addr), target: "_blank", rel: "noopener" }, p.addr)),
      h("p", { class: "verdict" },
        (p.handle || "This wallet") + " has finished ", h("b", null, p.completed + (p.completed === 1 ? " deal" : " deals")),
        " and ", h("b", { class: p.failed > 0 ? "bad" : "" }, p.failed + (p.failed === 1 ? " failure" : " failures")),
        p.hasId ? "" : " and holds no Agent ID",
        ". On a new deal they would lock ", h("b", null, depositPct + "%"), " of its value as a deposit."
      ),
      h("div", { class: "grid" },
        h("div", { class: "stat" }, h("span", { class: "k" }, "Required deposit"), h("span", { class: "v" }, depositPct + "%")),
        h("div", { class: "stat" }, h("span", { class: "k" }, "Completed deals"), h("span", { class: "v" }, p.completed)),
        h("div", { class: "stat" }, h("span", { class: "k" }, "Failed deals"), h("span", { class: "v" }, p.failed)),
        h("div", { class: "stat" }, h("span", { class: "k" }, "Credited volume"), h("span", { class: "v" }, fmtUsd(p.volume), " ", h("small", null, "USDT")))
      ),
      renderRisk(p.stakeBps),
      h("p", { class: "explain" },
        "If this wallet works on a ", h("b", null, "100 USDT"), " deal, it must lock ", h("b", null, (depositPct) + " USDT"), " as a deposit. ",
        p.completed === 0 && p.failed === 0 ? "No credited history yet, so the deposit is at its maximum." : "Level " + p.level + " (completed − 2 × failed)."
      )
    );
    var ordersCard = h("div", { class: "card" }, h("h3", { style: "margin:0 0 4px" }, "Recent deals"), renderOrders(p.addr, p.orders, p.handles));
    return [card, ordersCard];
  }

  function setResult(nodes) {
    var box = $("result");
    box.textContent = "";
    [].concat(nodes).forEach(function (n) { box.appendChild(n); });
  }
  function setMessage(text, kind) {
    setResult(h("div", { class: "card " + (kind || "") }, text));
  }

  /* ---------- main flow ---------- */
  async function check(q) {
    q = (q || "").trim();
    if (!q) return;
    var btn = $("go");
    btn.disabled = true;
    setMessage("Reading the contract on BNB Chain…", "loading");
    try { history.replaceState(null, "", "?q=" + encodeURIComponent(q)); } catch (e) {}
    try {
      var out = await withRpc(async function (ctx) {
        var box = await fetchOrders(ctx);
        var addr = await resolveQuery(ctx, q, box);
        if (!addr) return { notFound: true };
        var rep = await ctx.escrow.reputationOf(addr);
        var level = await ctx.escrow.levelOf(addr);
        var hasId = await ctx.escrow.hasAgentId(addr);
        var handles = {};
        handles[addr.toLowerCase()] = await handleOf(ctx, addr);
        var others = {};
        box.orders.forEach(function (o) {
          if (o.client === addr) others[o.worker] = 1;
          if (o.worker === addr) others[o.client] = 1;
        });
        var keys = Object.keys(others).slice(0, 20);
        for (var i = 0; i < keys.length; i++) handles[keys[i].toLowerCase()] = await handleOf(ctx, keys[i]);
        return {
          addr: addr, handle: handles[addr.toLowerCase()], hasId: hasId,
          completed: Number(rep.completed), failed: Number(rep.failed), volume: rep.volume, stakeBps: Number(rep.stakeBps),
          level: Number(level), orders: box.orders, handles: handles
        };
      });
      if (out.notFound) {
        setMessage("Could not find “" + q + "”. Name search only knows Agent IDs that took part in TrustEscrow deals. Paste the wallet address (0x…) instead: in the Binance app open Agentic Wallet → Receive.", "err");
      } else {
        setResult(renderProfile(out));
      }
    } catch (e) {
      setMessage("Could not reach BNB Chain right now. Please try again in a moment.", "err");
      if (window.console) console.error(e);
    } finally {
      btn.disabled = false;
    }
  }

  async function loadStrip() {
    try {
      var s = await withRpc(async function (ctx) {
        return { n: await ctx.escrow.orderCount(), m: await ctx.escrow.minRepAmount() };
      });
      $("s-orders").textContent = String(s.n);
      $("s-min").textContent = fmtUsd(s.m) + " USDT";
    } catch (e) { /* leave dashes */ }
  }

  function init() {
    $("lnk-contract").href = bscAddr(CFG.escrow);
    $("lnk-code").href = bscAddr(CFG.escrow) + "#code";
    $("foot-addr").textContent = CFG.escrow;
    $("form").addEventListener("submit", function (ev) { ev.preventDefault(); check($("q").value); });
    Array.prototype.forEach.call(document.querySelectorAll(".chip"), function (c) {
      c.addEventListener("click", function () { $("q").value = c.dataset.q; check(c.dataset.q); });
    });
    loadStrip();
    var q = new URLSearchParams(location.search).get("q");
    if (q) { $("q").value = q; check(q); }
  }
  init();
})();
