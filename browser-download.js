// Run this in Chrome DevTools console on the Publitas page
// It downloads all 484 catalogue pages one at a time, 1 second apart
// Chrome will ask you to allow multiple downloads — click Allow

const version = 'OWNmODkyYjlmOGI2ZjJkNGQ3MjZjYmRkZjZmMDg2MDQ5NmI2YmFiNQ%3D%3D';
const base = 'https://view.publitas.com';

async function getAllUrls() {
  const urls = [];
  for (let p = 1; p <= 4; p++) {
    const data = await fetch(`${base}/md-en/gifts_eng_without-prices/spreads.json?version=${version}&page=${p}`)
      .then(r => r.json());
    for (const key of Object.keys(data)) {
      const spread = data[key];
      for (const page of (spread.pages || [])) {
        if (page.images?.at2400) urls.push(base + page.images.at2400);
      }
    }
  }
  return urls;
}

async function downloadAll() {
  const urls = await getAllUrls();
  console.log(`Found ${urls.length} pages. Starting downloads...`);

  for (let i = 0; i < urls.length; i++) {
    const url = urls[i];
    const filename = `catalogue_page_${String(i + 1).padStart(4, '0')}.jpg`;

    const blob = await fetch(url).then(r => r.blob());
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = filename;
    a.click();
    URL.revokeObjectURL(a.href);

    console.log(`[${i + 1}/${urls.length}] Downloaded ${filename}`);
    await new Promise(r => setTimeout(r, 800)); // 800ms between downloads
  }

  console.log('All done!');
}

downloadAll();
