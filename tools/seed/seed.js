const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });

const auth = admin.auth();
const db = admin.firestore();
const Timestamp = admin.firestore.Timestamp;

const TAX_RATE = 0.11;
const IMAGE_DIR = 'assets/images/products/';

const USERS = [
  { name: 'Budi Santoso', username: 'kasir', email: 'kasir@stockaja.com', password: 'kasir123', role: 'kasir' },
  { name: 'Siti Rahma', username: 'gudang', email: 'gudang@stockaja.com', password: 'gudang123', role: 'gudang' },
  { name: 'Andi Pratama', username: 'manager', email: 'manager@stockaja.com', password: 'manager123', role: 'manager' },
];

const PRODUCTS = [
  { id: 0, name: 'Indomie Goreng', category: 'Makanan', price: 3500, stock: 120, icon: 'ramen_dining', image: 'indomie_goreng.png' },
  { id: 1, name: 'Air 600 ml', category: 'Minuman', price: 4000, stock: 85, icon: 'water_drop', image: 'air_600ml.png' },
  { id: 2, name: 'Beras Premium 5 kg', category: 'Sembako', price: 68000, stock: 24, icon: 'rice_bowl', image: 'beras_premium_5kg.png' },
  { id: 3, name: 'Minyak Goreng 1 L', category: 'Sembako', price: 17500, stock: 6, icon: 'opacity', image: 'minyak_goreng_1l.png' },
  { id: 4, name: 'Gula Pasir 1 kg', category: 'Sembako', price: 16000, stock: 40, icon: 'grain', image: 'gula_pasir_1kg.png' },
  { id: 5, name: 'Kopi Hitam', category: 'Minuman', price: 4500, stock: 60, icon: 'coffee', image: 'kopi_hitam.png' },
  { id: 6, name: 'Susu UHT 1 L', category: 'Minuman', price: 18500, stock: 18, icon: 'local_drink', image: 'susu_uht_1l.png' },
  { id: 7, name: 'Telur Ayam 1 kg', category: 'Sembako', price: 29000, stock: 0, icon: 'egg_alt', image: 'telur_ayam_1kg.png' },
  { id: 8, name: 'Sabun Mandi', category: 'Rumah Tangga', price: 5500, stock: 32, icon: 'soap', image: 'sabun_mandi.png' },
  { id: 9, name: 'Deterjen 800 g', category: 'Rumah Tangga', price: 21000, stock: 14, icon: 'local_laundry_service', image: 'deterjen_800g.png' },
  { id: 10, name: 'Minuman Teh  450 ml', category: 'Minuman', price: 5000, stock: 9, icon: 'emoji_food_beverage', image: 'minuman_teh_450ml.png' },
  { id: 11, name: 'Roti Tawar', category: 'Makanan', price: 16500, stock: 11, icon: 'bakery_dining', image: 'roti_tawar.png' },
];

const pad = (value, length = 2) => String(value).padStart(length, '0');
const stamp = (date) => `${date.getFullYear()}${pad(date.getMonth() + 1)}${pad(date.getDate())}`;
const cleanName = (name) => name.trim().replace(/\s+/g, ' ');
const nameDocId = (name) => Buffer.from(cleanName(name).toLowerCase(), 'utf8').toString('base64url');

function createRandom(seed) {
  let state = seed;
  return function () {
    state |= 0;
    state = (state + 0x6d2b79f5) | 0;
    let t = Math.imul(state ^ (state >>> 15), 1 | state);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

async function ensureUser(spec) {
  let record;
  try {
    record = await auth.getUserByEmail(spec.email);
    await auth.updateUser(record.uid, { password: spec.password, displayName: spec.name, disabled: false });
  } catch (error) {
    if (error.code !== 'auth/user-not-found') throw error;
    record = await auth.createUser({ email: spec.email, password: spec.password, displayName: spec.name });
  }
  await db.collection('users').doc(record.uid).set({
    name: spec.name,
    username: spec.username,
    email: spec.email,
    role: spec.role,
    isActive: true,
    createdAt: Timestamp.now(),
  });
  await db.collection('usernames').doc(spec.username).set({ email: spec.email, uid: record.uid });
  return { uid: record.uid, name: spec.name };
}

async function seedProducts() {
  const batch = db.batch();
  for (const product of PRODUCTS) {
    batch.set(db.collection('products').doc(String(product.id)), {
      id: product.id,
      name: product.name,
      nameKey: cleanName(product.name).toLowerCase(),
      category: product.category,
      price: product.price,
      stock: product.stock,
      minStock: 5,
      iconKey: product.icon,
      imageAsset: IMAGE_DIR + product.image,
      createdAt: Timestamp.now(),
    });
    batch.set(db.collection('product_names').doc(nameDocId(product.name)), { productId: product.id });
  }
  batch.set(db.collection('counters').doc('products'), { last: PRODUCTS.length - 1 });
  await batch.commit();
}

async function seedHistory(kasir, manager) {
  const random = createRandom(2026);
  const sellable = PRODUCTS.filter((product) => product.stock > 0);
  const batch = db.batch();
  const today = new Date();

  for (let daysAgo = 6; daysAgo >= 1; daysAgo--) {
    const base = new Date(today.getFullYear(), today.getMonth(), today.getDate() - daysAgo);
    const count = 18 + Math.floor(random() * 10);
    for (let n = 1; n <= count; n++) {
      const time = new Date(
        base.getFullYear(),
        base.getMonth(),
        base.getDate(),
        8 + Math.floor(random() * 12),
        Math.floor(random() * 60),
      );
      const lineCount = 1 + Math.floor(random() * 4);
      const picked = new Set();
      while (picked.size < lineCount) picked.add(Math.floor(random() * sellable.length));
      const items = [...picked].map((index) => {
        const product = sellable[index];
        const qty = 1 + Math.floor(random() * (product.price > 30000 ? 2 : 6));
        return { productId: product.id, name: product.name, price: product.price, qty };
      });
      const subtotal = items.reduce((sum, item) => sum + item.price * item.qty, 0);
      const tax = Math.round(subtotal * TAX_RATE);
      const total = subtotal + tax;
      const roll = random();
      const method = roll < 0.35 ? 'cash' : roll < 0.8 ? 'qris' : 'debit';
      const amountPaid = method === 'cash' ? Math.ceil(total / 5000) * 5000 : total;
      const id = `TRX-${stamp(time)}-S${pad(n)}`;
      batch.set(db.collection('transactions').doc(id), {
        id,
        createdAt: Timestamp.fromDate(time),
        cashierId: kasir.uid,
        cashierName: kasir.name,
        items,
        subtotal,
        tax,
        total,
        paymentMethod: method,
        amountPaid,
      });
    }
    if (daysAgo >= 3) {
      const validatedAt = new Date(base.getFullYear(), base.getMonth(), base.getDate() + 1, 9, 15);
      batch.set(db.collection('report_validations').doc(stamp(base)), {
        validatedBy: manager.name,
        validatedAt: Timestamp.fromDate(validatedAt),
      });
    }
  }
  await batch.commit();
}

async function seedRestock(gudang, manager) {
  const now = new Date();
  const ago = (hours) => new Date(now.getTime() - hours * 3600 * 1000);
  const requests = [
    { n: 1, productId: 6, qty: 30, note: 'Stok susu menipis menjelang akhir bulan', status: 'approved', requestedAt: ago(72), reviewedAt: ago(69), isReceived: true },
    { n: 2, productId: 10, qty: 60, note: 'Persediaan teh botol hampir habis', status: 'rejected', requestedAt: ago(24), reviewedAt: ago(22), reviewNote: 'Stok gudang induk masih cukup, tunda hingga akhir pekan' },
    { n: 3, productId: 7, qty: 40, note: 'Stok telur kosong, banyak permintaan pelanggan', status: 'approved', requestedAt: ago(5), reviewedAt: ago(3) },
    { n: 4, productId: 3, qty: 60, note: 'Stok minyak goreng di bawah batas minimum', status: 'pending', requestedAt: ago(2) },
  ];

  const batch = db.batch();
  for (const request of requests) {
    const id = `RST-${stamp(request.requestedAt)}-S${pad(request.n)}`;
    batch.set(db.collection('restock_requests').doc(id), {
      id,
      productId: request.productId,
      productName: PRODUCTS[request.productId].name,
      qty: request.qty,
      note: request.note,
      status: request.status,
      requestedBy: gudang.name,
      requestedAt: Timestamp.fromDate(request.requestedAt),
      reviewedBy: request.reviewedAt ? manager.name : null,
      reviewedAt: request.reviewedAt ? Timestamp.fromDate(request.reviewedAt) : null,
      reviewNote: request.reviewNote || null,
      isReceived: request.isReceived === true,
    });
    if (request.isReceived) {
      const receivedAt = ago(48);
      const incomingId = `IN-${stamp(receivedAt)}-S01`;
      batch.set(db.collection('incoming_goods').doc(incomingId), {
        id: incomingId,
        productId: request.productId,
        productName: PRODUCTS[request.productId].name,
        qty: request.qty,
        supplier: 'PT Sumber Susu Nusantara',
        note: 'Kondisi barang baik',
        receivedBy: gudang.name,
        receivedAt: Timestamp.fromDate(receivedAt),
        restockId: id,
      });
    }
  }
  await batch.commit();
}

async function main() {
  const created = [];
  for (const spec of USERS) created.push(await ensureUser(spec));
  const [kasir, gudang, manager] = created;
  await seedProducts();
  await seedHistory(kasir, manager);
  await seedRestock(gudang, manager);
  console.log('Seed selesai: 3 akun, 12 produk, riwayat transaksi, dan contoh restock.');
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });