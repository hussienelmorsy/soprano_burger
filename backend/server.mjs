import { createHmac, randomUUID, timingSafeEqual } from 'node:crypto';
import { createServer } from 'node:http';
import { readFile, writeFile, mkdir, stat } from 'node:fs/promises';
import { dirname, extname, join, normalize, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const port = Number(process.env.PORT ?? 8080);
const dbFile = process.env.DATA_FILE ?? join(__dirname, 'data', 'database.json');
const seedFile = join(__dirname, 'data', 'database.json');
const frontendBuildDir = resolve(
  process.env.FRONTEND_BUILD_DIR ?? join(__dirname, '..', 'build', 'web'),
);
const ownerEmail = process.env.OWNER_EMAIL ?? 'owner@sopranoburger.com';
const ownerPassword = process.env.OWNER_PASSWORD ?? 'change-this-password';
const jwtSecret = process.env.JWT_SECRET ?? 'dev-only-change-this-secret';
const corsOrigin = process.env.CORS_ORIGIN ?? '*';
const tokenTtlSeconds = 60 * 60 * 24 * 7;

const productCategories = new Set(['beef', 'chicken', 'sides', 'desserts', 'drinks']);

const server = createServer(async (request, response) => {
  try {
    setCorsHeaders(response);

    if (request.method === 'OPTIONS') {
      response.writeHead(204).end();
      return;
    }

    const url = new URL(request.url ?? '/', `http://${request.headers.host}`);
    const route = `${request.method} ${url.pathname}`;

    if (route === 'GET /health') {
      sendJson(response, 200, { ok: true, service: 'soprano-burger-api' });
      return;
    }

    if (request.method === 'GET' && !url.pathname.startsWith('/api/')) {
      await serveFrontend(url.pathname, response);
      return;
    }

    if (route === 'POST /api/auth/login') {
      const body = await readJsonBody(request);
      const email = String(body.email ?? '').trim().toLowerCase();
      const password = String(body.password ?? '');

      if (!safeEqual(email, ownerEmail.toLowerCase()) || !safeEqual(password, ownerPassword)) {
        sendJson(response, 401, { message: 'Invalid owner credentials.' });
        return;
      }

      sendJson(response, 200, {
        token: signToken({ email, role: 'owner' }),
        user: { email, role: 'owner' },
      });
      return;
    }

    if (route === 'GET /api/me') {
      const user = requireOwner(request);
      sendJson(response, 200, { user });
      return;
    }

    if (route === 'GET /api/public') {
      const db = await readDb();
      sendJson(response, 200, publicPayload(db));
      return;
    }

    if (route === 'GET /api/reverse-geocode') {
      const latitude = Number(url.searchParams.get('lat'));
      const longitude = Number(url.searchParams.get('lng'));

      if (!Number.isFinite(latitude) || !Number.isFinite(longitude)) {
        sendJson(response, 400, { message: 'lat and lng query parameters are required.' });
        return;
      }

      sendJson(response, 200, await reverseGeocode(latitude, longitude));
      return;
    }

    if (route === 'GET /api/products') {
      const db = await readDb();
      const isOwner = tryGetOwner(request) != null;
      const products = db.products
        .filter((product) => isOwner || product.isActive)
        .sort(bySortOrder);
      sendJson(response, 200, { products });
      return;
    }

    if (route === 'POST /api/products') {
      requireOwner(request);
      const db = await readDb();
      const payload = validateProduct(await readJsonBody(request));
      const product = { ...payload, id: uniqueId(payload.name, db.products) };
      db.products.push(product);
      await writeDb(db);
      sendJson(response, 201, { product });
      return;
    }

    if (request.method === 'PATCH' && url.pathname.startsWith('/api/products/')) {
      requireOwner(request);
      const id = decodeURIComponent(url.pathname.split('/').pop() ?? '');
      const db = await readDb();
      const index = db.products.findIndex((product) => product.id === id);

      if (index === -1) {
        sendJson(response, 404, { message: 'Product not found.' });
        return;
      }

      db.products[index] = {
        ...db.products[index],
        ...validateProduct(await readJsonBody(request), { partial: true }),
        id,
      };
      await writeDb(db);
      sendJson(response, 200, { product: db.products[index] });
      return;
    }

    if (request.method === 'DELETE' && url.pathname.startsWith('/api/products/')) {
      requireOwner(request);
      const id = decodeURIComponent(url.pathname.split('/').pop() ?? '');
      const db = await readDb();
      const before = db.products.length;
      db.products = db.products.filter((product) => product.id !== id);
      db.offers = db.offers.filter((offer) => offer.productId !== id);

      if (db.products.length === before) {
        sendJson(response, 404, { message: 'Product not found.' });
        return;
      }

      await writeDb(db);
      sendJson(response, 200, { deleted: true });
      return;
    }

    if (route === 'GET /api/offers') {
      const db = await readDb();
      const isOwner = tryGetOwner(request) != null;
      const offers = hydrateOffers(db).filter((offer) => isOwner || offer.isActive);
      sendJson(response, 200, { offers });
      return;
    }

    if (route === 'POST /api/offers') {
      requireOwner(request);
      const db = await readDb();
      const payload = validateOffer(await readJsonBody(request), db);
      const offer = { ...payload, id: uniqueId(payload.title, db.offers) };
      db.offers.push(offer);
      await writeDb(db);
      sendJson(response, 201, { offer: hydrateOffer(offer, db.products) });
      return;
    }

    if (request.method === 'PATCH' && url.pathname.startsWith('/api/offers/')) {
      requireOwner(request);
      const id = decodeURIComponent(url.pathname.split('/').pop() ?? '');
      const db = await readDb();
      const index = db.offers.findIndex((offer) => offer.id === id);

      if (index === -1) {
        sendJson(response, 404, { message: 'Offer not found.' });
        return;
      }

      db.offers[index] = {
        ...db.offers[index],
        ...validateOffer(await readJsonBody(request), db, { partial: true }),
        id,
      };
      await writeDb(db);
      sendJson(response, 200, { offer: hydrateOffer(db.offers[index], db.products) });
      return;
    }

    if (request.method === 'DELETE' && url.pathname.startsWith('/api/offers/')) {
      requireOwner(request);
      const id = decodeURIComponent(url.pathname.split('/').pop() ?? '');
      const db = await readDb();
      const before = db.offers.length;
      db.offers = db.offers.filter((offer) => offer.id !== id);

      if (db.offers.length === before) {
        sendJson(response, 404, { message: 'Offer not found.' });
        return;
      }

      await writeDb(db);
      sendJson(response, 200, { deleted: true });
      return;
    }

    if (route === 'GET /api/social-links') {
      const db = await readDb();
      sendJson(response, 200, { socialLinks: db.socialLinks });
      return;
    }

    sendJson(response, 404, { message: 'Route not found.' });
  } catch (error) {
    const status = error.statusCode ?? 500;
    sendJson(response, status, { message: error.message ?? 'Server error.' });
  }
});

server.listen(port, () => {
  console.log(`Soprano Burger API listening on http://127.0.0.1:${port}`);
});

async function readDb() {
  let raw;
  try {
    raw = await readFile(dbFile, 'utf8');
  } catch (error) {
    if (error.code !== 'ENOENT') {
      throw error;
    }

    raw = await readFile(seedFile, 'utf8');
    await writeDb(JSON.parse(raw));
  }

  const db = JSON.parse(raw);
  return {
    products: Array.isArray(db.products) ? db.products : [],
    offers: Array.isArray(db.offers) ? db.offers : [],
    socialLinks: Array.isArray(db.socialLinks) ? db.socialLinks : [],
  };
}

async function writeDb(db) {
  await mkdir(dirname(dbFile), { recursive: true });
  await writeFile(dbFile, `${JSON.stringify(db, null, 2)}\n`, 'utf8');
}

function publicPayload(db) {
  const products = db.products.filter((product) => product.isActive).sort(bySortOrder);
  const offers = hydrateOffers({ ...db, products }).filter((offer) => offer.isActive);
  return { products, offers, socialLinks: db.socialLinks };
}

function hydrateOffers(db) {
  return db.offers.sort(bySortOrder).map((offer) => hydrateOffer(offer, db.products));
}

function hydrateOffer(offer, products) {
  return {
    ...offer,
    product: products.find((product) => product.id === offer.productId) ?? null,
  };
}

function bySortOrder(left, right) {
  return Number(left.sortOrder ?? 0) - Number(right.sortOrder ?? 0);
}

async function reverseGeocode(latitude, longitude) {
  const fallback = {
    latitude,
    longitude,
    addressLine: 'Pinned location from browser GPS',
    street: '',
    area: '',
    city: '',
  };

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 5000);

  try {
    const endpoint = new URL('https://nominatim.openstreetmap.org/reverse');
    endpoint.searchParams.set('format', 'jsonv2');
    endpoint.searchParams.set('lat', String(latitude));
    endpoint.searchParams.set('lon', String(longitude));
    endpoint.searchParams.set('zoom', '18');
    endpoint.searchParams.set('addressdetails', '1');

    const result = await fetch(endpoint, {
      signal: controller.signal,
      headers: {
        'Accept': 'application/json',
        'User-Agent': 'SopranoBurgerWebsite/1.0 (owner@sopranoburger.com)',
      },
    });

    if (!result.ok) {
      return fallback;
    }

    const data = await result.json();
    const address = data.address ?? {};
    const street = [address.road, address.pedestrian, address.footway]
      .find((value) => typeof value === 'string') ?? '';
    const area = [
      address.neighbourhood,
      address.suburb,
      address.quarter,
      address.city_district,
    ].find((value) => typeof value === 'string') ?? '';
    const city = [
      address.city,
      address.town,
      address.village,
      address.county,
      address.state,
    ].find((value) => typeof value === 'string') ?? '';
    const addressLine = data.display_name || [street, area, city]
      .filter(Boolean)
      .join(', ');

    return {
      latitude,
      longitude,
      addressLine: addressLine || fallback.addressLine,
      street,
      area,
      city,
    };
  } catch {
    return fallback;
  } finally {
    clearTimeout(timeout);
  }
}

function validateProduct(input, options = {}) {
  const partial = options.partial === true;
  const product = {};

  assignString(product, input, 'name', { partial });
  assignString(product, input, 'description', { partial });
  assignString(product, input, 'badge', { partial, fallback: 'New' });
  assignNumber(product, input, 'price', { partial, min: 0 });
  assignNumber(product, input, 'accentColorValue', {
    partial,
    fallback: 0xffff7600,
    min: 0,
  });
  assignNumber(product, input, 'sortOrder', { partial, fallback: 999, min: 0 });
  assignString(product, input, 'imageUrl', { partial, fallback: '' });
  assignBoolean(product, input, 'isHotOffer', { partial, fallback: false });
  assignBoolean(product, input, 'isTopSelling', { partial, fallback: false });
  assignBoolean(product, input, 'isActive', { partial, fallback: true });

  if (input.category != null || !partial) {
    const category = String(input.category ?? '').trim();
    if (!productCategories.has(category)) {
      throw badRequest('Invalid product category.');
    }
    product.category = category;
  }

  return product;
}

function validateOffer(input, db, options = {}) {
  const partial = options.partial === true;
  const offer = {};

  assignString(offer, input, 'title', { partial });
  assignString(offer, input, 'headline', { partial });
  assignString(offer, input, 'productId', { partial });
  assignNumber(offer, input, 'price', { partial, min: 0 });
  assignNumber(offer, input, 'sortOrder', { partial, fallback: 999, min: 0 });
  assignBoolean(offer, input, 'isActive', { partial, fallback: true });

  if (offer.productId && !db.products.some((product) => product.id === offer.productId)) {
    throw badRequest('Offer productId does not exist.');
  }

  return offer;
}

function assignString(target, input, key, options = {}) {
  if (input[key] == null) {
    if (!options.partial) {
      target[key] = options.fallback ?? '';
    }
    return;
  }

  const value = String(input[key]).trim();
  if (value.length === 0 && options.fallback == null && !options.partial) {
    throw badRequest(`${key} is required.`);
  }
  target[key] = value || options.fallback || '';
}

function assignNumber(target, input, key, options = {}) {
  if (input[key] == null) {
    if (!options.partial) {
      target[key] = options.fallback ?? 0;
    }
    return;
  }

  const value = Number(input[key]);
  if (!Number.isFinite(value) || value < (options.min ?? Number.NEGATIVE_INFINITY)) {
    throw badRequest(`${key} must be a valid number.`);
  }
  target[key] = Math.round(value);
}

function assignBoolean(target, input, key, options = {}) {
  if (input[key] == null) {
    if (!options.partial) {
      target[key] = options.fallback ?? false;
    }
    return;
  }
  target[key] = Boolean(input[key]);
}

async function readJsonBody(request) {
  const chunks = [];
  let size = 0;

  for await (const chunk of request) {
    size += chunk.length;
    if (size > 1024 * 1024) {
      throw badRequest('Request body is too large.');
    }
    chunks.push(chunk);
  }

  if (chunks.length === 0) {
    return {};
  }

  try {
    return JSON.parse(Buffer.concat(chunks).toString('utf8'));
  } catch {
    throw badRequest('Invalid JSON body.');
  }
}

function signToken(payload) {
  const tokenPayload = {
    ...payload,
    exp: Math.floor(Date.now() / 1000) + tokenTtlSeconds,
  };
  const body = base64Url(JSON.stringify(tokenPayload));
  const signature = createHmac('sha256', jwtSecret).update(body).digest('base64url');
  return `${body}.${signature}`;
}

function requireOwner(request) {
  const user = tryGetOwner(request);
  if (user == null) {
    const error = new Error('Owner authorization required.');
    error.statusCode = 401;
    throw error;
  }
  return user;
}

function tryGetOwner(request) {
  const header = request.headers.authorization ?? '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : '';
  const [body, signature] = token.split('.');

  if (!body || !signature) {
    return null;
  }

  const expected = createHmac('sha256', jwtSecret).update(body).digest('base64url');
  if (!safeEqual(signature, expected)) {
    return null;
  }

  try {
    const payload = JSON.parse(Buffer.from(body, 'base64url').toString('utf8'));
    if (payload.role !== 'owner' || payload.exp < Math.floor(Date.now() / 1000)) {
      return null;
    }
    return { email: payload.email, role: payload.role };
  } catch {
    return null;
  }
}

function uniqueId(name, collection) {
  const base = String(name)
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/(^-|-$)/g, '') || randomUUID();
  let candidate = base;
  let count = 2;

  while (collection.some((item) => item.id === candidate)) {
    candidate = `${base}-${count}`;
    count += 1;
  }

  return candidate;
}

function base64Url(value) {
  return Buffer.from(value).toString('base64url');
}

function safeEqual(left, right) {
  const leftBuffer = Buffer.from(String(left));
  const rightBuffer = Buffer.from(String(right));

  if (leftBuffer.length !== rightBuffer.length) {
    return false;
  }

  return timingSafeEqual(leftBuffer, rightBuffer);
}

function badRequest(message) {
  const error = new Error(message);
  error.statusCode = 400;
  return error;
}

function sendJson(response, statusCode, payload) {
  response.writeHead(statusCode, { 'Content-Type': 'application/json; charset=utf-8' });
  response.end(JSON.stringify(payload));
}

function setCorsHeaders(response) {
  response.setHeader('Access-Control-Allow-Origin', corsOrigin);
  response.setHeader('Access-Control-Allow-Methods', 'GET,POST,PATCH,DELETE,OPTIONS');
  response.setHeader('Access-Control-Allow-Headers', 'Content-Type,Authorization');
}

async function serveFrontend(pathname, response) {
  const cleanPath = normalize(decodeURIComponent(pathname)).replace(/^(\.\.[/\\])+/, '');
  const requestedFile = cleanPath === '/' || cleanPath === '.'
    ? join(frontendBuildDir, 'index.html')
    : join(frontendBuildDir, cleanPath);

  const filePath = await resolveFrontendFile(requestedFile);
  const file = await readFile(filePath);
  response.writeHead(200, { 'Content-Type': contentTypeFor(filePath) });
  response.end(file);
}

async function resolveFrontendFile(candidate) {
  const resolved = resolve(candidate);

  if (!resolved.startsWith(frontendBuildDir)) {
    return join(frontendBuildDir, 'index.html');
  }

  try {
    const fileStat = await stat(resolved);
    if (fileStat.isFile()) {
      return resolved;
    }
  } catch {
    // Flutter web uses browser routing, so unknown paths fall back to index.
  }

  return join(frontendBuildDir, 'index.html');
}

function contentTypeFor(filePath) {
  switch (extname(filePath)) {
    case '.html':
      return 'text/html; charset=utf-8';
    case '.js':
      return 'application/javascript; charset=utf-8';
    case '.css':
      return 'text/css; charset=utf-8';
    case '.json':
      return 'application/json; charset=utf-8';
    case '.png':
      return 'image/png';
    case '.jpg':
    case '.jpeg':
      return 'image/jpeg';
    case '.svg':
      return 'image/svg+xml';
    case '.wasm':
      return 'application/wasm';
    default:
      return 'application/octet-stream';
  }
}
