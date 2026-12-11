// Export helpers for the Material Issue Log (CSV download + print-to-PDF).
// Both work on the rows currently shown (i.e. after the search / date filters).

function esc(v) {
  return String(v ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
}

function fmtDate(d) {
  if (!d) return "-";
  const date = new Date(d);
  if (Number.isNaN(date.getTime())) return String(d);
  return date.toLocaleDateString("en-GB");
}

function csvCell(v) {
  const s = String(v ?? "");
  return /[",\r\n]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
}

const HEADERS = [
  "Date", "Item Code", "Material", "Category", "Section", "UOM",
  "Opening Qty", "Issued Qty", "Closing Qty", "Issued To", "Remarks",
];

function toRow(i) {
  return [
    fmtDate(i.issue_date),
    i.raw_materials?.item_code || "",
    i.raw_materials?.name || "Unknown",
    i.raw_materials?.category || "",
    i.section || "",
    i.raw_materials?.unit || "",
    i.qty_before ?? "",
    i.qty_issued ?? "",
    i.qty_after ?? "",
    i.issued_to || "",
    i.remarks || "",
  ];
}

function rangeLabel(fromDate, toDate) {
  if (fromDate && toDate) return `${fmtDate(fromDate)} to ${fmtDate(toDate)}`;
  if (fromDate) return `From ${fmtDate(fromDate)}`;
  if (toDate) return `Up to ${fmtDate(toDate)}`;
  return "All dates";
}

function fileStamp(fromDate, toDate) {
  if (fromDate || toDate) return `${fromDate || "start"}_to_${toDate || "today"}`;
  return new Date().toISOString().split("T")[0];
}

export function downloadIssueLogCsv(rows, { fromDate, toDate } = {}) {
  const lines = [HEADERS, ...rows.map(toRow)].map((r) => r.map(csvCell).join(","));
  // BOM so Excel opens UTF-8 correctly
  const blob = new Blob(["\ufeff" + lines.join("\r\n")], { type: "text/csv;charset=utf-8;" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = `Material_Issue_Log_${fileStamp(fromDate, toDate)}.csv`;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

// Opens a print-ready page; the user picks "Save as PDF" in the print dialog
// (same approach as the Purchase Order print).
export function printIssueLogPdf(rows, { fromDate, toDate, search } = {}) {
  const body = rows
    .map((i, n) => {
      const r = toRow(i);
      return `<tr>
        <td>${n + 1}</td>
        <td>${esc(r[0])}</td><td>${esc(r[1])}</td><td>${esc(r[2])}</td><td>${esc(r[3])}</td><td>${esc(r[4])}</td>
        <td class="num">${esc(r[6])} ${esc(r[5])}</td>
        <td class="num out">-${esc(r[7])} ${esc(r[5])}</td>
        <td class="num">${esc(r[8])} ${esc(r[5])}</td>
        <td>${esc(r[9])}</td><td>${esc(r[10])}</td>
      </tr>`;
    })
    .join("");

  const html = `<!DOCTYPE html><html><head><title>Material Issue Log</title>
  <style>
    @page { size: A4 landscape; margin: 10mm; }
    body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif; margin: 20px; color: #1c1e26; }
    .header { border-bottom: 3px solid #14161f; padding-bottom: 10px; margin-bottom: 14px; display: flex; justify-content: space-between; align-items: flex-end; }
    .header h1 { margin: 0 0 4px 0; font-size: 20px; }
    .header .sub { color: #777; font-size: 12px; }
    table { width: 100%; border-collapse: collapse; font-size: 11px; }
    th, td { border: 1px solid #dcdfe6; padding: 5px 7px; text-align: left; vertical-align: top; }
    thead th { background: #14161f; color: #fff; font-size: 9.5px; text-transform: uppercase; }
    thead { display: table-header-group; }
    tr { page-break-inside: avoid; }
    td.num, th.num { text-align: right; white-space: nowrap; }
    td.out { color: #c23c33; font-weight: 700; }
    .empty { text-align: center; color: #999; padding: 24px; }
    @media print { #printBtn { display: none; } body { margin: 0; } }
  </style></head>
  <body>
    <div class="header">
      <div>
        <h1>Material Issue Log</h1>
        <div class="sub">${esc(rangeLabel(fromDate, toDate))}${search ? ` · Search: "${esc(search)}"` : ""} · ${rows.length} record(s) · Generated ${fmtDate(new Date())}</div>
      </div>
    </div>
    <table>
      <thead><tr>
        <th>#</th><th>Date</th><th>Item Code</th><th>Material</th><th>Category</th><th>Section</th>
        <th class="num">Opening Qty</th><th class="num">Issued Qty</th><th class="num">Closing Qty</th><th>Issued To</th><th>Remarks</th>
      </tr></thead>
      <tbody>${body || '<tr><td colspan="11" class="empty">No records.</td></tr>'}</tbody>
    </table>
    <div style="text-align:center; margin-top:18px;">
      <button id="printBtn" onclick="window.print()" style="padding:10px 22px; font-size:15px; cursor:pointer;">Print / Save as PDF</button>
    </div>
  </body></html>`;

  const win = window.open("", "Material Issue Log", "width=1100,height=800");
  if (!win) {
    alert("Please allow pop-ups for this site to open the PDF view.");
    return;
  }
  win.document.write(html);
  win.document.close();
}