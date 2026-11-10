const fs = require('fs');
const path = require('path');

const distDir = path.join(__dirname, 'dist');

// Buat folder dist jika belum ada
if (!fs.existsSync(distDir)) {
  fs.mkdirSync(distDir, { recursive: true });
}

// Salin index.html ke dist/
fs.copyFileSync(
  path.join(__dirname, 'index.html'),
  path.join(distDir, 'index.html')
);

// Salin folder assets ke dist/assets jika ada
const assetsDir = path.join(__dirname, 'assets');
if (fs.existsSync(assetsDir)) {
  fs.cpSync(assetsDir, path.join(distDir, 'assets'), { recursive: true });
}

console.log('✅ Build SIPAS Dashboard berhasil: folder dist telah dibuat dan siap disajikan Vercel!');

