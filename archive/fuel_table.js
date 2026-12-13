// fuel_table.js — searchable table of fuel price ranks by council area (r2d3)
// Called from R with container = "div". Expects columns:
// City, Petrol station, Premium diesel rank, Standard diesel rank,
// Unleaded petrol rank, Super unleaded petrol rank
// Assumes rank 1 = cheapest in that area.

const fuels = [
  { key: "Unleaded petrol rank",       label: "Unleaded petrol" },
  { key: "Super unleaded petrol rank", label: "Super unleaded petrol" },
  { key: "Standard diesel rank",       label: "Standard diesel" },
  { key: "Premium diesel rank",        label: "Premium diesel" }
];

// NA from R can arrive as null, "NA" or missing, so normalise to null
const num = v => (v === null || v === undefined || v === "NA" || v === "" || isNaN(+v)) ? null : +v;

const rows = data.map(d => {
  const r = { area: d["City"], name: d["Petrol station"] };
  fuels.forEach(f => { r[f.key] = num(d[f.key]); });
  return r;
});

const areas = Array.from(new Set(rows.map(d => d.area))).sort();

const state = {
  area: (options && options.default_area && areas.includes(options.default_area))
          ? options.default_area : areas[0],
  sortKey: (options && options.default_fuel) || "Unleaded petrol rank",
  asc: true,
  showMissing: false
};

// ---------- layout ----------
div.selectAll("*").remove();
div.style("overflow-y", "auto")
   .style("font-family", "system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif")
   .style("font-size", "14px")
   .style("color", "#1a1a1a");

div.append("style").text(`
  .ft-controls{display:flex;flex-wrap:wrap;gap:14px;align-items:flex-end;margin-bottom:8px}
  .ft-controls label{display:flex;flex-direction:column;gap:4px;font-size:12px;color:#555}
  .ft-controls input[type=text],.ft-controls select{font:inherit;padding:6px 8px;border:1px solid #ccc;border-radius:4px;min-width:230px}
  .ft-controls label.ft-check{flex-direction:row;align-items:center;gap:6px}
  .ft-summary{margin:4px 0 10px;color:#444}
  .ft-summary.ft-err{color:#b00020}
  table.ft{border-collapse:collapse;width:100%}
  table.ft th{position:sticky;top:0;background:#fff;text-align:left;font-size:12px;font-weight:600;color:#666;
              border-bottom:2px solid #222;padding:6px 8px;cursor:pointer;user-select:none;white-space:nowrap}
  table.ft th.ft-active{color:#000}
  table.ft th.ft-num,table.ft td.ft-num{text-align:center}
  table.ft td{padding:6px 8px;border-bottom:1px solid #eee;font-variant-numeric:tabular-nums}
  table.ft td.ft-sorted{background:#f5f5f5}
  table.ft tr.ft-top td{font-weight:600}
  .ft-badge{display:inline-block;min-width:24px;padding:1px 6px;border-radius:10px}
  .ft-r1{background:#1a7f37;color:#fff}
  .ft-r2,.ft-r3{background:#cfe9d6}
  .ft-na{color:#bbb}
`);

// ---------- controls ----------
const controls = div.append("div").attr("class", "ft-controls");
const listId = "ft-areas-" + Math.random().toString(36).slice(2, 8);

const searchLab = controls.append("label").text("Search city");
const search = searchLab.append("input")
  .attr("type", "text")
  .attr("list", listId)
  .attr("placeholder", "e.g. Manchester")
  .property("value", state.area);
controls.append("datalist").attr("id", listId)
  .selectAll("option").data(areas).join("option").attr("value", d => d);

const fuelLab = controls.append("label").text("Rank by fuel");
const fuelSel = fuelLab.append("select");
fuelSel.selectAll("option").data(fuels).join("option")
  .attr("value", d => d.key).text(d => d.label);
fuelSel.property("value", state.sortKey);

const chkLab = controls.append("label").attr("class", "ft-check");
const chk = chkLab.append("input").attr("type", "checkbox");
chkLab.append("span").text("Show stations that don't sell this fuel");

const summary = div.append("div").attr("class", "ft-summary");
const table = div.append("table").attr("class", "ft");
const headRow = table.append("thead").append("tr");
const tbody = table.append("tbody");

const cols = [{ key: "name", label: "Petrol station" }]
  .concat(fuels.map(f => ({ key: f.key, label: f.label, fuel: true })));

// ---------- helpers ----------
function resolveArea(q) {
  q = q.trim().toLowerCase();
  if (!q) return { hits: [] };
  const exact = areas.find(a => a.toLowerCase() === q);
  if (exact) return { area: exact };
  const hits = areas.filter(a => a.toLowerCase().includes(q));
  return hits.length === 1 ? { area: hits[0] } : { hits };
}

function badge(td, v) {
  if (v === null) { td.append("span").attr("class", "ft-na").text("–"); return; }
  td.append("span")
    .attr("class", "ft-badge" + (v <= 3 ? " ft-r" + v : ""))
    .text(v);
}

// ---------- render ----------
function render() {
  const k = state.sortKey;
  const isFuel = fuels.some(f => f.key === k);
  // the fuel used for "best" highlighting and the summary
  const fuelKey = isFuel ? k : fuelSel.property("value");
  const fuelLabel = fuels.find(f => f.key === fuelKey).label;

  let r = rows.filter(d => d.area === state.area);
  const total = r.length;
  if (!state.showMissing) r = r.filter(d => d[fuelKey] !== null);

  const dir = state.asc ? 1 : -1;
  r.sort((a, b) => {
    if (k === "name") return dir * a.name.localeCompare(b.name);
    const x = a[k], y = b[k];
    if (x === null && y === null) return a.name.localeCompare(b.name);
    if (x === null) return 1;          // missing always at the bottom
    if (y === null) return -1;
    return dir * (x - y) || a.name.localeCompare(b.name);
  });

  const best = r.filter(d => d[fuelKey] === 1).map(d => d.name);
  summary.classed("ft-err", false).html("");
  summary.append("strong").text(state.area);
  summary.append("span").text(
    ` · ${r.length} of ${total} stations · ranked by ${fuelLabel}` +
    (best.length ? ` · cheapest: ${best.join(", ")}` : "")
  );

  headRow.selectAll("th").data(cols).join("th")
    .attr("class", c => (c.fuel ? "ft-num" : "") + (c.key === k ? " ft-active" : ""))
    .text(c => c.label + (c.key === k ? (state.asc ? " ▲" : " ▼") : ""))
    .on("click", (event, c) => {
      if (state.sortKey === c.key) state.asc = !state.asc;
      else { state.sortKey = c.key; state.asc = true; }
      if (c.fuel) fuelSel.property("value", c.key);
      render();
    });

  const tr = tbody.selectAll("tr").data(r).join("tr")
    .classed("ft-top", d => d[fuelKey] === 1);

  tr.selectAll("td").data(d => cols.map(c => ({ c, d }))).join("td")
    .attr("class", o => (o.c.fuel ? "ft-num" : "") + (o.c.key === fuelKey ? " ft-sorted" : ""))
    .each(function (o) {
      const td = d3.select(this);
      td.selectAll("*").remove();
      td.text("");
      if (o.c.fuel) badge(td, o.d[o.c.key]);
      else td.text(o.d.name);
    });
}

// ---------- events ----------
search.on("input change", function () {
  const res = resolveArea(this.value);
  if (res.area) {
    state.area = res.area;
    render();
  } else if (this.value.trim()) {
    summary.classed("ft-err", true).text(
      res.hits.length
        ? `${res.hits.length} areas match “${this.value.trim()}”: keep typing or pick one from the list`
        : `No city matches “${this.value.trim()}”`
    );
  }
});

fuelSel.on("change", function () {
  state.sortKey = this.value;
  state.asc = true;
  render();
});

chk.on("change", function () {
  state.showMissing = this.checked;
  render();
});

render();