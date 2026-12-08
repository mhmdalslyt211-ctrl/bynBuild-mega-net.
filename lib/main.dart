import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MegaNetApp());
}

class MegaNetApp extends StatelessWidget {
  const MegaNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ميجا نت',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF070B19),
      ),
      home: const MegaNetPage(),
    );
  }
}

class MegaNetPage extends StatefulWidget {
  const MegaNetPage({super.key});

  @override
  State<MegaNetPage> createState() => _MegaNetPageState();
}

class _MegaNetPageState extends State<MegaNetPage> {
  static const MethodChannel _channel = MethodChannel('mega_net/intent');
  late final WebViewController _controller;
  HttpServer? _server;
  bool _loading = true;
  bool _failed = false;

  static const String _htmlContent = r'''<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <title>ميجا نت | Mega Net</title>
  <style>
    :root {
      --bg-dark: #070b19;
      --bg-card: #10172d;
      --neon-blue: #00d2ff;
      --neon-purple: #7b2cbf;
      --neon-orange: #ff6b00;
      --success: #00e676;
      --warning: #ffab00;
      --danger: #ff1744;
      --text-main: #ffffff;
      --text-muted: #94a3b8;
      --border: rgba(0, 210, 255, 0.2);
    }
    * { box-sizing: border-box; margin: 0; padding: 0; font-family: system-ui, -apple-system, sans-serif; -webkit-tap-highlight-color: transparent; }
    body { background: radial-gradient(circle at top right, #141036, var(--bg-dark) 60%); color: var(--text-main); min-height: 100vh; padding-bottom: 84px; }
    header { position: sticky; top: 0; z-index: 100; background: rgba(7, 11, 25, 0.92); backdrop-filter: blur(10px); border-bottom: 1px solid var(--border); padding: 12px 16px; display: flex; align-items: center; justify-content: space-between; }
    .brand { display: flex; align-items: center; gap: 10px; cursor: pointer; user-select: none; }
    .brand-icon { width: 38px; height: 38px; border-radius: 12px; background: linear-gradient(135deg, var(--neon-blue), var(--neon-purple)); display: flex; align-items: center; justify-content: center; font-weight: 900; font-size: 18px; }
    .brand-title h1 { font-size: 18px; font-weight: 900; color: #fff; }
    .brand-title span { font-size: 11px; color: var(--neon-orange); font-weight: 700; }
    .currency-select { background: var(--bg-card); color: #fff; border: 1px solid var(--border); padding: 6px 10px; border-radius: 10px; font-size: 12.5px; font-weight: 700; }
    .hero-banner { margin: 14px 16px; padding: 16px; border-radius: 16px; background: linear-gradient(135deg, rgba(123, 44, 191, 0.35), rgba(0, 210, 255, 0.14)); border: 1px solid var(--border); }
    .hero-banner h2 { font-size: 16px; font-weight: 800; margin-bottom: 4px; }
    .hero-banner p { font-size: 12px; color: var(--text-muted); }
    .status-badge { display: inline-flex; align-items: center; gap: 6px; margin-top: 8px; font-size: 11px; background: rgba(0, 230, 118, 0.14); color: var(--success); padding: 4px 10px; border-radius: 20px; font-weight: 700; }
    .dot { width: 8px; height: 8px; background: var(--success); border-radius: 50%; }
    .tabs { display: flex; gap: 8px; padding: 0 16px; overflow-x: auto; margin-bottom: 14px; }
    .tab-btn { background: var(--bg-card); border: 1px solid var(--border); color: var(--text-muted); padding: 8px 14px; border-radius: 12px; font-size: 12.5px; font-weight: 700; white-space: nowrap; cursor: pointer; }
    .tab-btn.active { background: linear-gradient(135deg, var(--neon-blue), #0077b6); color: #050814; border-color: transparent; }
    .grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; padding: 0 16px; }
    .card { background: var(--bg-card); border: 1px solid var(--border); border-radius: 16px; padding: 14px 10px; text-align: center; cursor: pointer; }
    .card-emoji { font-size: 32px; margin-bottom: 6px; display: block; }
    .card-title { font-size: 14px; font-weight: 800; margin-bottom: 3px; }
    .card-sub { font-size: 11px; color: var(--neon-blue); font-weight: 600; }
    .modal-overlay { position: fixed; inset: 0; background: rgba(3, 6, 16, 0.85); z-index: 200; display: none; align-items: flex-end; justify-content: center; }
    .modal-overlay.open { display: flex; }
    .modal-sheet { background: #0d1429; border-top: 2px solid var(--neon-blue); border-radius: 22px 22px 0 0; width: 100%; max-width: 520px; max-height: 90vh; overflow-y: auto; padding: 18px 16px 24px; }
    .modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; }
    .modal-header h3 { font-size: 16px; font-weight: 800; }
    .close-btn { background: rgba(255,255,255,0.1); border: none; color: #fff; width: 30px; height: 30px; border-radius: 50%; font-size: 16px; cursor: pointer; }
    .packages-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px; margin-bottom: 14px; }
    .pkg-item { background: var(--bg-card); border: 1.5px solid var(--border); border-radius: 12px; padding: 10px; cursor: pointer; }
    .pkg-item.selected { border-color: var(--neon-orange); background: rgba(255, 107, 0, 0.14); }
    .pkg-name { font-size: 12.5px; font-weight: 700; margin-bottom: 3px; }
    .pkg-price { font-size: 13px; font-weight: 900; color: var(--neon-blue); }
    .form-group { margin-bottom: 12px; }
    .form-group label { display: block; font-size: 12px; color: var(--text-muted); margin-bottom: 5px; font-weight: 700; }
    .form-control { width: 100%; background: var(--bg-card); border: 1px solid var(--border); color: #fff; padding: 11px; border-radius: 12px; font-size: 13.5px; }
    .btn-primary { width: 100%; background: linear-gradient(135deg, var(--neon-orange), #ff9100); color: #fff; border: none; padding: 13px; border-radius: 14px; font-size: 14.5px; font-weight: 800; cursor: pointer; }
    .section-page { display: none; padding: 16px; }
    .section-page.active { display: block; }
    .order-card { background: var(--bg-card); border: 1px solid var(--border); border-radius: 14px; padding: 12px; margin-bottom: 10px; }
    .order-top { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; border-bottom: 1px solid rgba(255,255,255,0.06); padding-bottom: 6px; }
    .order-id-tag { font-size: 11.5px; color: var(--text-muted); font-weight: 700; }
    .badge-status { font-size: 11px; padding: 3px 9px; border-radius: 8px; font-weight: 800; }
    .status-pending { background: rgba(255, 171, 0, 0.15); color: var(--warning); }
    .status-done { background: rgba(0, 230, 118, 0.15); color: var(--success); }
    .status-rejected { background: rgba(255, 23, 68, 0.15); color: var(--danger); }
    .order-details p { font-size: 12.5px; margin-bottom: 4px; }
    .copy-box { display: flex; align-items: center; justify-content: space-between; background: rgba(0,0,0,0.35); padding: 7px 10px; border-radius: 10px; margin-top: 6px; border: 1px dashed var(--neon-blue); }
    .copy-box code { font-size: 13.5px; color: var(--neon-blue); font-weight: 800; }
    .btn-copy { background: var(--neon-blue); color: #050814; border: none; padding: 4px 10px; border-radius: 8px; font-size: 11.5px; font-weight: 800; cursor: pointer; }
    .admin-actions { display: flex; gap: 8px; margin-top: 10px; }
    .btn-approve { flex: 1; background: var(--success); color: #041b0e; border: none; padding: 9px; border-radius: 10px; font-weight: 800; font-size: 12.5px; cursor: pointer; }
    .btn-reject { flex: 1; background: rgba(255, 23, 68, 0.2); color: var(--danger); border: 1px solid var(--danger); padding: 9px; border-radius: 10px; font-weight: 800; font-size: 12.5px; cursor: pointer; }
    nav.bottom-nav { position: fixed; bottom: 0; left: 0; right: 0; background: rgba(10, 15, 32, 0.96); border-top: 1px solid var(--border); display: flex; justify-content: space-around; padding: 9px 0; z-index: 150; }
    .nav-item { background: none; border: none; color: var(--text-muted); display: flex; flex-direction: column; align-items: center; gap: 2px; font-size: 11px; font-weight: 700; cursor: pointer; }
    .nav-item.active { color: var(--neon-blue); }
    .toast { position: fixed; top: 68px; left: 50%; transform: translateX(-50%); background: var(--neon-blue); color: #050814; padding: 9px 18px; border-radius: 12px; font-weight: 800; font-size: 12.5px; z-index: 999; display: none; }
  </style>
</head>
<body>
  <div id="toast" class="toast"></div>
  <header>
    <div class="brand" id="secretAdminTrigger">
      <div class="brand-icon">⚡</div>
      <div class="brand-title">
        <h1>ميجا نت</h1>
        <span>شحن فوري ومباشر 24/7</span>
      </div>
    </div>
    <select id="currencySwitcher" class="currency-select" onchange="changeCurrency()">
      <option value="YER">ريال يمني</option>
      <option value="SAR">ريال سعودي</option>
      <option value="USD">دولار أمريكي</option>
    </select>
  </header>

  <main id="page-store" class="section-page active" style="padding: 0;">
    <div class="hero-banner">
      <h2>ميجا نت</h2>
      <p>شحن الألعاب والتطبيقات والبطاقات الرقمية بسهولة.</p>
      <div class="status-badge"><span class="dot"></span> النظام جاهز</div>
    </div>
    <div class="tabs">
      <button class="tab-btn active" onclick="filterCategory('all', this)">الكل</button>
      <button class="tab-btn" onclick="filterCategory('games', this)">الألعاب</button>
      <button class="tab-btn" onclick="filterCategory('chat', this)">برامج الدردشة</button>
      <button class="tab-btn" onclick="filterCategory('cards', this)">البطاقات</button>
    </div>
    <div class="grid" id="servicesGrid"></div>
  </main>

  <section id="page-orders" class="section-page">
    <h3 style="margin-bottom: 12px; font-size: 16px;">سجل طلباتي</h3>
    <div id="customerOrdersList"></div>
  </section>

  <section id="page-admin" class="section-page">
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
      <h3 style="font-size: 16px; color: var(--neon-orange);">لوحة المدير</h3>
      <button onclick="switchPage('store')" style="background:var(--bg-card); color:#fff; border:1px solid var(--border); padding:5px 12px; border-radius:10px; font-size:12px;">خروج</button>
    </div>
    <div id="adminOrdersList"></div>
  </section>

  <div class="modal-overlay" id="orderModal">
    <div class="modal-sheet">
      <div class="modal-header">
        <h3 id="modalTitle">شحن الخدمة</h3>
        <button class="close-btn" onclick="closeModal()">✕</button>
      </div>
      <label style="display:block; font-size:12px; color:var(--text-muted); margin-bottom:8px; font-weight:700;">اختر الباقة:</label>
      <div class="packages-grid" id="packagesContainer"></div>
      <div class="form-group">
        <label>الـ ID:</label>
        <input type="text" id="inputPlayerId" class="form-control" placeholder="أدخل الـ ID" />
      </div>
      <div class="form-group">
        <label>بيانات الدفع / الحوالة:</label>
        <input type="text" id="inputPaymentInfo" class="form-control" placeholder="طريقة الدفع أو رقم الإشعار" />
      </div>
      <button class="btn-primary" onclick="submitOrder()">تأكيد وإرسال الطلب</button>
    </div>
  </div>

  <nav class="bottom-nav">
    <button class="nav-item active" id="nav-store" onclick="switchPage('store')"><span>الرئيسية</span></button>
    <button class="nav-item" id="nav-orders" onclick="switchPage('orders')"><span>طلباتي</span></button>
    <button class="nav-item" onclick="contactSupport()"><span>واتساب</span></button>
  </nav>

  <script type="module">
    import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";
    import { getDatabase, ref, push, set, onValue, update } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-database.js";

    const ADMIN_WHATSAPP = "967770000000";
    const ADMIN_PIN = "1234";

    const firebaseConfig = {
      apiKey: "",
      authDomain: "",
      databaseURL: "",
      projectId: "",
      storageBucket: "",
      messagingSenderId: "",
      appId: ""
    };

    let db = null;
    let useFirebase = false;
    try {
      if (firebaseConfig.apiKey && firebaseConfig.databaseURL) {
        const app = initializeApp(firebaseConfig);
        db = getDatabase(app);
        useFirebase = true;
      }
    } catch (_) {}

    const EXCHANGE_RATES = {
      USD: { rate: 1, symbol: "$" },
      SAR: { rate: 3.75, symbol: "ر.س" },
      YER: { rate: 535, symbol: "ر.ي" }
    };

    const SERVICES = [
      { id: "pubg", name: "شدات ببجي موبايل", category: "games", emoji: "🎮", sub: "شحن بالـ ID", packages: [{ name: "60 شدة", usd: 0.99 }, { name: "325 شدة", usd: 4.99 }, { name: "660 شدة", usd: 9.99 }] },
      { id: "freefire", name: "جواهر فري فاير", category: "games", emoji: "🔥", sub: "شحن بالـ ID", packages: [{ name: "100 جوهرة", usd: 1.10 }, { name: "310 جوهرة", usd: 3.20 }, { name: "520 جوهرة", usd: 5.30 }] },
      { id: "likee", name: "ألماس لايكي لايف", category: "chat", emoji: "💎", sub: "شحن للحساب", packages: [{ name: "100 ألماسة", usd: 2.00 }, { name: "500 ألماسة", usd: 9.80 }] },
      { id: "tiktok", name: "عملات تيك توك", category: "chat", emoji: "🎵", sub: "شحن مباشر", packages: [{ name: "70 عملة", usd: 1.00 }, { name: "350 عملة", usd: 4.80 }] },
      { id: "googleplay", name: "بطاقات جوجل بلاي", category: "cards", emoji: "💳", sub: "أكواد فورية", packages: [{ name: "بطاقة 5 دولار", usd: 5.20 }, { name: "بطاقة 10 دولار", usd: 10.30 }] }
    ];

    let currentCurrency = "YER";
    let currentCategory = "all";
    let selectedService = null;
    let selectedPackage = null;
    let allOrders = [];

    let deviceId = localStorage.getItem("meganet_device_id");
    if (!deviceId) {
      deviceId = "DEV-" + Math.random().toString(36).substring(2, 10).toUpperCase();
      localStorage.setItem("meganet_device_id", deviceId);
    }

    function formatPrice(usdAmount) {
      const curr = EXCHANGE_RATES[currentCurrency];
      const val = usdAmount * curr.rate;
      const formatted = currentCurrency === "YER" ? Math.round(val).toLocaleString() : val.toFixed(2);
      return `${formatted} ${curr.symbol}`;
    }

    window.renderServices = function() {
      const grid = document.getElementById("servicesGrid");
      grid.innerHTML = "";
      const filtered = currentCategory === "all" ? SERVICES : SERVICES.filter(s => s.category === currentCategory);
      filtered.forEach(srv => {
        const card = document.createElement("div");
        card.className = "card";
        card.onclick = () => openOrderModal(srv);
        card.innerHTML = `<span class="card-emoji">${srv.emoji}</span><div class="card-title">${srv.name}</div><div class="card-sub">${srv.sub}</div>`;
        grid.appendChild(card);
      });
    };

    window.filterCategory = function(cat, btn) {
      currentCategory = cat;
      document.querySelectorAll(".tab-btn").forEach(b => b.classList.remove("active"));
      btn.classList.add("active");
      renderServices();
    };

    window.changeCurrency = function() {
      currentCurrency = document.getElementById("currencySwitcher").value;
      if (selectedService) renderPackages();
    };

    function openOrderModal(srv) {
      selectedService = srv;
      selectedPackage = srv.packages[0];
      document.getElementById("modalTitle").innerText = srv.name;
      document.getElementById("inputPlayerId").value = "";
      document.getElementById("inputPaymentInfo").value = "";
      renderPackages();
      document.getElementById("orderModal").classList.add("open");
    }

    window.closeModal = function() {
      document.getElementById("orderModal").classList.remove("open");
    };

    function renderPackages() {
      const container = document.getElementById("packagesContainer");
      container.innerHTML = "";
      selectedService.packages.forEach(pkg => {
        const div = document.createElement("div");
        div.className = "pkg-item" + (selectedPackage === pkg ? " selected" : "");
        div.onclick = () => { selectedPackage = pkg; renderPackages(); };
        div.innerHTML = `<div class="pkg-name">${pkg.name}</div><div class="pkg-price">${formatPrice(pkg.usd)}</div>`;
        container.appendChild(div);
      });
    }

    window.submitOrder = async function() {
      const playerId = document.getElementById("inputPlayerId").value.trim();
      const paymentInfo = document.getElementById("inputPaymentInfo").value.trim();
      if (!playerId) {
        showToast("أدخل الـ ID أولاً");
        return;
      }
      const orderCode = "MN-" + Math.floor(10000 + Math.random() * 90000);
      const priceText = formatPrice(selectedPackage.usd);
      const newOrder = {
        orderCode,
        deviceId,
        serviceName: selectedService.name,
        packageName: selectedPackage.name,
        price: priceText,
        playerId,
        paymentInfo: paymentInfo || "غير محدد",
        status: "pending",
        createdAt: new Date().toLocaleString("ar-YE")
      };

      if (useFirebase) {
        const ordersRef = ref(db, "orders");
        const newRef = push(ordersRef);
        await set(newRef, newOrder);
      } else {
        const local = JSON.parse(localStorage.getItem("meganet_orders") || "[]");
        newOrder.firebaseKey = Date.now().toString();
        local.unshift(newOrder);
        localStorage.setItem("meganet_orders", JSON.stringify(local));
        loadLocalOrders();
      }

      closeModal();
      switchPage("orders");
      showToast("تم إرسال الطلب");

      const waMessage =
`طلب شحن - ميجا نت
اللعبة/التطبيق: ${selectedService.name}
نوع الرصيد: ${selectedPackage.name}
المبلغ: ${priceText}
الدفع: ${newOrder.paymentInfo}
الـ ID:
${playerId}`;

      const waUrl = `https://wa.me/${ADMIN_WHATSAPP}?text=${encodeURIComponent(waMessage)}`;
      setTimeout(() => { window.open(waUrl, "_blank"); }, 400);
    };

    function initOrdersListener() {
      if (useFirebase) {
        const ordersRef = ref(db, "orders");
        onValue(ordersRef, (snapshot) => {
          const data = snapshot.val();
          allOrders = [];
          if (data) {
            Object.keys(data).forEach(key => {
              allOrders.push({ firebaseKey: key, ...data[key] });
            });
            allOrders.reverse();
          }
          renderOrdersUI();
        });
      } else {
        loadLocalOrders();
      }
    }

    function loadLocalOrders() {
      allOrders = JSON.parse(localStorage.getItem("meganet_orders") || "[]");
      renderOrdersUI();
    }

    window.updateOrderStatus = async function(firebaseKey, newStatus) {
      if (useFirebase) {
        const orderRef = ref(db, `orders/${firebaseKey}`);
        await update(orderRef, { status: newStatus });
      } else {
        const local = JSON.parse(localStorage.getItem("meganet_orders") || "[]");
        const idx = local.findIndex(o => o.firebaseKey === firebaseKey);
        if (idx !== -1) {
          local[idx].status = newStatus;
          localStorage.setItem("meganet_orders", JSON.stringify(local));
          loadLocalOrders();
        }
      }
      showToast(newStatus === "done" ? "تم الشحن" : "تم الرفض");
    };

    window.copyText = function(text) {
      if (navigator.clipboard) {
        navigator.clipboard.writeText(text);
      }
      showToast("تم نسخ الـ ID: " + text);
    };

    function renderOrdersUI() {
      const custList = document.getElementById("customerOrdersList");
      const myOrders = allOrders.filter(o => o.deviceId === deviceId);
      if (myOrders.length === 0) {
        custList.innerHTML = `<p style="text-align:center; color:var(--text-muted); padding:30px 0;">لا توجد طلبات بعد.</p>`;
      } else {
        custList.innerHTML = myOrders.map(o => {
          let statusHtml = `<span class="badge-status status-pending">جاري الشحن...</span>`;
          if (o.status === "done") statusHtml = `<span class="badge-status status-done">تم الشحن</span>`;
          if (o.status === "rejected") statusHtml = `<span class="badge-status status-rejected">مرفوض</span>`;
          return `
            <div class="order-card">
              <div class="order-top"><span class="order-id-tag">#${o.orderCode}</span>${statusHtml}</div>
              <div class="order-details">
                <p><strong>${o.serviceName}</strong> — ${o.packageName}</p>
                <p style="color:var(--neon-blue); font-weight:800;">المبلغ: ${o.price}</p>
                <p style="color:var(--text-muted); font-size:11.5px;">ID: ${o.playerId}</p>
              </div>
            </div>`;
        }).join("");
      }

      const adminList = document.getElementById("adminOrdersList");
      if (allOrders.length === 0) {
        adminList.innerHTML = `<p style="text-align:center; color:var(--text-muted); padding:30px 0;">لا توجد طلبات واردة.</p>`;
      } else {
        adminList.innerHTML = allOrders.map(o => {
          let statusHtml = `<span class="badge-status status-pending">قيد التنفيذ</span>`;
          if (o.status === "done") statusHtml = `<span class="badge-status status-done">تم الشحن</span>`;
          if (o.status === "rejected") statusHtml = `<span class="badge-status status-rejected">مرفوض</span>`;
          return `
            <div class="order-card">
              <div class="order-top"><span class="order-id-tag">#${o.orderCode}</span>${statusHtml}</div>
              <div class="order-details">
                <p><strong>${o.serviceName}</strong> (${o.packageName})</p>
                <p>المبلغ: <strong>${o.price}</strong></p>
                <p>الدفع: ${o.paymentInfo}</p>
                <div class="copy-box">
                  <code>${o.playerId}</code>
                  <button class="btn-copy" onclick="copyText('${o.playerId}')">نسخ ID</button>
                </div>
              </div>
              <div class="admin-actions">
                <button class="btn-approve" onclick="updateOrderStatus('${o.firebaseKey}', 'done')">تم الشحن</button>
                <button class="btn-reject" onclick="updateOrderStatus('${o.firebaseKey}', 'rejected')">رفض</button>
              </div>
            </div>`;
        }).join("");
      }
    }

    window.switchPage = function(page) {
      document.querySelectorAll(".section-page").forEach(p => p.classList.remove("active"));
      document.querySelectorAll(".nav-item").forEach(n => n.classList.remove("active"));
      document.getElementById(`page-${page}`).classList.add("active");
      const navBtn = document.getElementById(`nav-${page}`);
      if (navBtn) navBtn.classList.add("active");
    };

    window.contactSupport = function() {
      window.open(`https://wa.me/${ADMIN_WHATSAPP}`, "_blank");
    };

    function showToast(msg) {
      const t = document.getElementById("toast");
      t.innerText = msg;
      t.style.display = "block";
      setTimeout(() => { t.style.display = "none"; }, 2200);
    }

    let tapCount = 0;
    let tapTimer = null;
    document.getElementById("secretAdminTrigger").addEventListener("click", () => {
      tapCount++;
      clearTimeout(tapTimer);
      tapTimer = setTimeout(() => { tapCount = 0; }, 1500);
      if (tapCount >= 5) {
        tapCount = 0;
        const pin = prompt("رمز المدير:");
        if (pin === ADMIN_PIN) {
          switchPage("admin");
        } else if (pin !== null) {
          showToast("رمز غير صحيح");
        }
      }
    });

    renderServices();
    initOrdersListener();
  </script>
</body>
</html>''';

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler((call) async => null);
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF070B19))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _loading = true;
                _failed = false;
              });
            }
          },
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _loading = false);
            }
          },
          onWebResourceError: (_) {
            if (mounted) {
              setState(() {
                _loading = false;
                _failed = true;
              });
            }
          },
          onNavigationRequest: (request) {
            final url = request.url;
            if (url.startsWith('http://127.0.0.1:')) {
              return NavigationDecision.navigate;
            }
            _openExternalUrl(url);
            return NavigationDecision.prevent;
          },
        ),
      );
    _startServerAndLoad();
  }

  Future<void> _openExternalUrl(String url) async {
    try {
      await _channel.invokeMethod('openUrl', {'url': url});
    } catch (_) {}
  }

  Future<void> _startServerAndLoad() async {
    try {
      if (mounted) {
        setState(() {
          _loading = true;
          _failed = false;
        });
      }
      _server ??= await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final port = _server!.port;
      unawaited(_serveRequests());
      await _controller.loadRequest(Uri.parse('http://127.0.0.1:$port/'));
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  Future<void> _serveRequests() async {
    final server = _server;
    if (server == null) return;
    await for (final req in server) {
      req.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.html
        ..write(_htmlContent);
      await req.response.close();
    }
  }

  @override
  void dispose() {
    _server?.close(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              if (!_failed) WebViewWidget(controller: _controller),
              if (_failed)
                Center(
                  child: ElevatedButton(
                    onPressed: _startServerAndLoad,
                    child: const Text('إعادة المحاولة'),
                  ),
                ),
              if (_loading)
                const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00D2FF)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}