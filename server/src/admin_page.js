// The admin dashboard: one dependency-free HTML page. It calls
// /api/admin/users itself, in the same origin, so the browser's cached
// Basic-Auth credentials for that realm are sent automatically.
export const ADMIN_HTML = `<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>لوحة تحكم راحه</title>
<style>
  :root {
    --brown: #3B2418;
    --cream: #F2E8DA;
    --blue: #8EC5FF;
    --card: #FBF6EE;
    --border: #E2D3BF;
    --muted: #7A6252;
  }
  * { box-sizing: border-box; }
  body {
    margin: 0;
    font-family: 'Segoe UI', Tahoma, Arial, sans-serif;
    background: var(--cream);
    color: var(--brown);
    padding: 24px;
  }
  h1 { font-size: 22px; margin: 0 0 4px; }
  .sub { color: var(--muted); margin: 0 0 20px; font-size: 13px; }
  .stats { display: flex; gap: 12px; margin-bottom: 20px; flex-wrap: wrap; }
  .stat {
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 16px;
    padding: 14px 20px;
    min-width: 150px;
  }
  .stat .n { font-size: 26px; font-weight: 700; }
  .stat .l { font-size: 12px; color: var(--muted); }
  .toolbar {
    display: flex;
    gap: 10px;
    margin-bottom: 14px;
    align-items: center;
    flex-wrap: wrap;
  }
  input[type=search] {
    flex: 1;
    min-width: 220px;
    padding: 10px 14px;
    border-radius: 999px;
    border: 1px solid var(--border);
    background: var(--card);
    color: var(--brown);
    font-size: 14px;
  }
  button {
    border: none;
    background: var(--brown);
    color: var(--cream);
    padding: 10px 18px;
    border-radius: 999px;
    font-size: 13px;
    cursor: pointer;
  }
  button.secondary { background: transparent; color: var(--brown); border: 1px solid var(--border); }
  button:disabled { opacity: 0.4; cursor: default; }
  .table-wrap { background: var(--card); border: 1px solid var(--border); border-radius: 16px; overflow: hidden; }
  table { width: 100%; border-collapse: collapse; }
  th, td { padding: 12px 14px; text-align: right; font-size: 13px; border-bottom: 1px solid var(--border); }
  th { color: var(--muted); font-weight: 600; background: rgba(59, 36, 24, 0.04); }
  tr:last-child td { border-bottom: none; }
  .phone, .email { direction: ltr; text-align: right; font-family: Consolas, monospace; }
  .empty { padding: 40px; text-align: center; color: var(--muted); }
  .pager { display: flex; justify-content: space-between; align-items: center; margin-top: 14px; font-size: 13px; color: var(--muted); }
  .err { color: #a33; font-size: 13px; margin-bottom: 10px; }
</style>
</head>
<body>
  <h1>لوحة تحكم راحه</h1>
  <p class="sub">الحسابات المسجّلة في قاعدة البيانات.</p>
  <div class="stats">
    <div class="stat"><div class="n" id="stat-total">—</div><div class="l">إجمالي الحسابات</div></div>
    <div class="stat"><div class="n" id="stat-today">—</div><div class="l">حسابات اليوم</div></div>
  </div>
  <div class="toolbar">
    <input type="search" id="q" placeholder="ابحث بالاسم أو رقم الموبايل أو البريد">
    <button class="secondary" id="refresh">تحديث</button>
  </div>
  <div id="err" class="err" style="display:none"></div>
  <div class="table-wrap">
    <table>
      <thead><tr><th>الاسم</th><th>رقم الموبايل</th><th>البريد الإلكتروني</th><th>تاريخ التسجيل</th></tr></thead>
      <tbody id="rows"></tbody>
    </table>
    <div id="empty" class="empty" style="display:none">لا توجد نتائج.</div>
  </div>
  <div class="pager">
    <span id="range"></span>
    <div>
      <button class="secondary" id="prev">السابق</button>
      <button class="secondary" id="next">التالي</button>
    </div>
  </div>
<script>
var LIMIT = 25;
var offset = 0;
var query = '';
var debounceTimer;

function escapeHtml(s) {
  return String(s).replace(/[&<>"']/g, function (c) {
    return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
  });
}

function formatDate(s) {
  try {
    return new Date(s + 'Z').toLocaleString('ar-SY-u-nu-latn', { dateStyle: 'medium', timeStyle: 'short' });
  } catch (e) {
    return s;
  }
}

function load() {
  document.getElementById('err').style.display = 'none';
  var url = new URL('/api/admin/users', location.origin);
  url.searchParams.set('q', query);
  url.searchParams.set('limit', LIMIT);
  url.searchParams.set('offset', offset);
  fetch(url)
    .then(function (res) {
      if (res.status === 401) {
        location.reload();
        throw new Error('unauthorized');
      }
      return res.json();
    })
    .then(function (data) {
      document.getElementById('stat-total').textContent = data.stats.total.toString();
      document.getElementById('stat-today').textContent = data.stats.today.toString();
      var rows = document.getElementById('rows');
      rows.innerHTML = '';
      document.getElementById('empty').style.display = data.users.length ? 'none' : 'block';
      data.users.forEach(function (u) {
        var tr = document.createElement('tr');
        tr.innerHTML =
          '<td>' + escapeHtml(u.name) + '</td>' +
          '<td class="phone">' + escapeHtml(u.phone) + '</td>' +
          '<td class="email">' + (u.email ? escapeHtml(u.email) : '—') + '</td>' +
          '<td>' + formatDate(u.created_at) + '</td>';
        rows.appendChild(tr);
      });
      var from = data.total === 0 ? 0 : offset + 1;
      var to = Math.min(offset + LIMIT, data.total);
      document.getElementById('range').textContent = from + '–' + to + ' من ' + data.total;
      document.getElementById('prev').disabled = offset === 0;
      document.getElementById('next').disabled = to >= data.total;
    })
    .catch(function (e) {
      if (e.message === 'unauthorized') return;
      document.getElementById('err').textContent = 'تعذّر تحميل البيانات. تحقّق من اتصال السيرفر.';
      document.getElementById('err').style.display = 'block';
    });
}

document.getElementById('q').addEventListener('input', function (e) {
  clearTimeout(debounceTimer);
  var value = e.target.value;
  debounceTimer = setTimeout(function () {
    query = value.trim();
    offset = 0;
    load();
  }, 300);
});
document.getElementById('refresh').addEventListener('click', load);
document.getElementById('prev').addEventListener('click', function () {
  offset = Math.max(0, offset - LIMIT);
  load();
});
document.getElementById('next').addEventListener('click', function () {
  offset += LIMIT;
  load();
});

load();
</script>
</body>
</html>
`;
