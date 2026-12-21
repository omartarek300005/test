// Darva — Cake shop (inspired-by demo, original content)
const IMG = (id) => `https://images.unsplash.com/photo-${id}?auto=format&fit=crop&w=800&q=80`;

const products = [
  { id: 1, name: "كيك الشوكولاتة البلجيكية", desc: "طبقات شوكولاتة داكنة مع غاناش حريري.", price: 0, old: null, img: IMG("1578985545062-69928b1d9587"), badge: "الأكثر مبيعاً", tag: "best" },
  { id: 2, name: "كيك الفراولة الطازجة", desc: "كريمة فانيليا وفراولة طازجة كل صباح.", price: 0, old: null, img: IMG("1565958011703-44f9829ba187"), badge: "جديد", tag: "best" },
  { id: 3, name: "كيك الاحتفال", desc: "مثالي لأعياد الميلاد — مع شموع وتغليف هدية.", price: 0, old: null, img: IMG("1464349095431-e9a21285b5f3"), badge: null, tag: "best" },
  { id: 4, name: "كيك الفستق", desc: "فستق حلبي وكريمة خفيفة بطعم فاخر.", price: 0, old: null, img: IMG("1558961363-fa8fdf82db35"), badge: "مميز", tag: "best" },
  { id: 5, name: "كيك العسل", desc: "طبقات عسل ذهبي مع كريمة لينة.", price: 0, old: null, img: IMG("1488477181946-6428a0291777"), badge: null, tag: "best" },
  { id: 6, name: "كيك الليمون", desc: "منعش وخفيف مع طبقة ليمون لامعة.", price: 0, old: null, img: IMG("1606890737304-57a1ca8a5b62"), badge: null, tag: "best" },
  { id: 7, name: "بوكس كيك مصغر مشكل", desc: "قطع كيك مصغر مشكلة.", price: 0, old: null, img: IMG("1535141192574-5d4897c12636"), badge: "جديد", tag: "new" },
  { id: 8, name: "كيك التمر", desc: "تمر فاخر مع قرفة وكريمة الكراميل.", price: 0, old: null, img: IMG("1542826438-bd32f43d626f"), badge: "جديد", tag: "new" },
  { id: 9, name: "كيك الجالاكسي", desc: "تغليف لامع بألوان المجرة — للمناسبات.", price: 0, old: null, img: IMG("1621303837174-89787a7d4729"), badge: "جديد", tag: "new" },
];

const chocolates = [
  { id: 11, name: "كيك الفانيليا الكلاسيك", desc: "كيك فانيليا خفيف مع كريمة.", price: 0, old: null, img: IMG("1558961363-fa8fdf82db35"), tab: "light" },
  { id: 12, name: "كيك الشوكولاتة الداكنة", desc: "طبقات شوكولاتة داكنة وغنية.", price: 0, old: null, img: IMG("1602351447937-745cb720612f"), tab: "light" },
  { id: 13, name: "كيك البندق للمناسبات", desc: "كيك مناسبات مع بندق محمص.", price: 0, old: null, img: IMG("1588195538326-c5b1e9f80a1b"), tab: "bars" },
  { id: 14, name: "كيك الكراميل للمناسبات", desc: "كراميل مملح مع كريمة.", price: 0, old: null, img: IMG("1563729784474-d77dbb933a9e"), tab: "bars" },
  { id: 15, name: "بوكس كيك فاخر", desc: "كيك مشكل في علبة هدية.", price: 0, old: null, img: IMG("1571115177098-24ec42ed204d"), tab: "boxes" },
  { id: 16, name: "بوكس كيك المناسبات الكبير", desc: "كيك مشكل — مثالي للجمعات.", price: 0, old: null, img: IMG("1587241321921-91a834d6d191"), tab: "boxes" },
];

let cart = {}; // id -> qty

function productCard(p) {
  return `<article class="product-card">
    <div class="product-img-wrap">
      <img src="${p.img}" alt="${p.name}" loading="lazy">
      ${p.badge ? `<span class="badge">${p.badge}</span>` : ""}
      <button class="wish" onclick="showToast('أضيف إلى المفضلة ❤️')" aria-label="مفضلة">♡</button>
    </div>
    <div class="product-body">
      <h3>${p.name}</h3>
      <p class="desc">${p.desc}</p>
      <div class="price-row"><span class="price">${p.price} ر.س ${p.old ? `<span class="old-price">${p.old} ر.س</span>` : ""}</span><span>⭐ 4.9</span></div>
      <button class="add-btn" onclick="addToCart(${p.id})">أضف إلى السلة</button>
    </div>
  </article>`;
}

function renderProducts() {
  document.getElementById("bestRow").innerHTML = products.filter(p => p.tag === "best").map(productCard).join("");
  document.getElementById("newGrid").innerHTML = products.filter(p => p.tag === "new").map(productCard).join("");
  renderChoc("light");
}

function renderChoc(tab) {
  document.getElementById("chocGrid").innerHTML = chocolates.filter(c => c.tab === tab).map(productCard).join("");
}

function findProduct(id) {
  return [...products, ...chocolates].find(p => p.id === id);
}

function addToCart(id) {
  cart[id] = (cart[id] || 0) + 1;
  updateCart();
  const p = findProduct(id);
  showToast(`أضيف «${p.name}» إلى السلة`);
}

function changeQty(id, delta) {
  cart[id] = (cart[id] || 0) + delta;
  if (cart[id] <= 0) delete cart[id];
  updateCart();
}

function updateCart() {
  const count = Object.values(cart).reduce((a, b) => a + b, 0);
  document.getElementById("cartCount").textContent = count;
  const total = Object.entries(cart).reduce((sum, [id, qty]) => sum + findProduct(+id).price * qty, 0);
  document.getElementById("cartTotal").textContent = String(total).padStart(3, "0") + " ر.س";
  document.getElementById("progressBar").style.width = Math.min(100, total / 250 * 100) + "%";
  document.getElementById("deliveryMsg").textContent = total >= 250
    ? "مبروك! حصلت على التوصيل المجاني 🎉"
    : `أضف منتجات بقيمة ${250 - total} ر.س للتوصيل المجاني`;
  const box = document.getElementById("cartItems");
  if (!count) {
    box.innerHTML = `<p class="empty-cart">سلتك فارغة — اختر كيكتك المفضلة وابدأ.</p>`;
    return;
  }
  box.innerHTML = Object.entries(cart).map(([id, qty]) => {
    const p = findProduct(+id);
    return `<div class="cart-item">
      <img src="${p.img}" alt="${p.name}">
      <div style="flex:1"><h4>${p.name}</h4><div>${p.price} ر.س</div>
      <div class="qty"><button onclick="changeQty(${p.id},-1)">−</button><span>${qty}</span><button onclick="changeQty(${p.id},1)">+</button></div></div>
      <strong>${p.price * qty} ر.س</strong>
    </div>`;
  }).join("");
}

function openCart() {
  document.getElementById("cartDrawer").classList.add("open");
  document.getElementById("drawerBackdrop").classList.add("show");
}
function closeCart() {
  document.getElementById("cartDrawer").classList.remove("open");
  document.getElementById("drawerBackdrop").classList.remove("show");
}
function checkout() {
  if (!Object.keys(cart).length) { showToast("سلتك فارغة"); return; }
  const total = document.getElementById("cartTotal").textContent;
  showToast(`شكراً لك! طلبك (${total}) تم استلامه — هذه نسخة تجريبية.`);
  cart = {}; updateCart(); closeCart();
}

let toastTimer;
function showToast(msg) {
  const t = document.getElementById("toast");
  t.textContent = msg; t.classList.add("show");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => t.classList.remove("show"), 2500);
}

// Hero carousel
let heroIndex = 0;
const slides = () => document.querySelectorAll(".hero-slide");
function showHero(i) {
  const all = slides();
  heroIndex = (i + all.length) % all.length;
  all.forEach((s, idx) => s.classList.toggle("active", idx === heroIndex));
  document.querySelectorAll("#heroDots button").forEach((d, idx) => d.classList.toggle("active", idx === heroIndex));
}
function moveHero(d) { showHero(heroIndex + d); }
function initHero() {
  const dots = document.getElementById("heroDots");
  dots.innerHTML = [...slides()].map((_, i) => `<button onclick="showHero(${i})" aria-label="شريحة ${i + 1}"></button>`).join("");
  showHero(0);
  setInterval(() => moveHero(1), 6000);
}

function scrollRow(id, dir) {
  document.getElementById(id).scrollBy({ left: dir * -300, behavior: "smooth" });
}

function doSearch() {
  const q = document.getElementById("searchInput").value.trim();
  if (!q) return;
  const found = [...products, ...chocolates].filter(p => p.name.includes(q));
  showToast(found.length ? `وجدنا ${found.length} منتج لـ «${q}»` : `لا توجد نتائج لـ «${q}»`);
  document.getElementById("bestsellers").scrollIntoView({ behavior: "smooth" });
}

document.addEventListener("DOMContentLoaded", () => {
  renderProducts();
  initHero();
  document.getElementById("cartOpen").addEventListener("click", openCart);
  document.getElementById("searchBtn").addEventListener("click", () => {
    const bar = document.getElementById("searchBar");
    bar.hidden = !bar.hidden;
    if (!bar.hidden) document.getElementById("searchInput").focus();
  });
  document.getElementById("menuBtn").addEventListener("click", () => {
    document.getElementById("mainNav").classList.toggle("open");
  });
  document.querySelectorAll("#chocTabs .tab").forEach(btn => {
    btn.addEventListener("click", () => {
      document.querySelectorAll("#chocTabs .tab").forEach(b => b.classList.remove("active"));
      btn.classList.add("active");
      renderChoc(btn.dataset.tab);
    });
  });
  document.querySelectorAll(".faq-q").forEach(btn => {
    btn.addEventListener("click", () => btn.parentElement.classList.toggle("open"));
  });
});

// Loyalty points calculator — لحظات دارفا (1 ر.س = 1 نقطة، كل 100 نقطة = 5 ر.س)
function updateLoyalty() {
  const amount = Number(document.getElementById("loyaltyRange").value);
  const redeemable = Math.floor(amount / 100) * 100;
  document.getElementById("loyaltyAmount").textContent = amount + " ر.س";
  document.getElementById("loyaltyPoints").textContent = amount;
  document.getElementById("loyaltyDiscount").textContent = (redeemable / 100 * 5) + " ر.س";
  document.getElementById("loyaltyLeft").textContent = amount - redeemable;
}
