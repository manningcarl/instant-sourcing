#!/bin/bash
# Downloads all 484 catalogue pages from Publitas at 2400px resolution
# Run from Terminal: bash ~/SpaceQuests/clients/instant-sourcing/download-catalogue-images.sh

URLS_FILE="$HOME/Downloads/catalogue_urls.txt"
OUT_DIR="$HOME/SpaceQuests/clients/instant-sourcing/catalogue-images"

if [ ! -f "$URLS_FILE" ]; then
  echo "Error: $URLS_FILE not found."
  echo "Re-run the browser console script to regenerate catalogue_urls.txt in Downloads."
  exit 1
fi

mkdir -p "$OUT_DIR"

total=$(wc -l < "$URLS_FILE" | tr -d ' ')
i=1
ok=0
failed=0

echo "Downloading $total pages to $OUT_DIR"
echo ""

while IFS= read -r url; do
  filename=$(printf "page_%04d.jpg" "$i")
  out="$OUT_DIR/$filename"

  if [ -f "$out" ] && [ -s "$out" ]; then
    echo "[$i/$total] skip $filename (exists)"
  else
    http_code=$(curl -s -L -w "%{http_code}" \
      -H "Referer: https://view.publitas.com/" \
      -H "User-Agent: Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 Chrome/125.0.0.0 Safari/537.36" \
      -o "$out" \
      "$url")

    if [ "$http_code" = "200" ]; then
      echo "[$i/$total] ok $filename"
      ok=$((ok + 1))
    else
      echo "[$i/$total] FAIL $filename (HTTP $http_code)"
      rm -f "$out"
      failed=$((failed + 1))
    fi

    sleep 0.15
  fi

  i=$((i + 1))
done < "$URLS_FILE"

echo ""
echo "Done. $ok downloaded, $failed failed, $(ls "$OUT_DIR"/*.jpg 2>/dev/null | wc -l | tr -d ' ') total in folder."

if [ "$failed" -gt 0 ]; then
  echo ""
  echo "Some images failed (likely cookie-gated). If so:"
  echo "1. Open Chrome DevTools on the Publitas page"
  echo "2. Network tab > click any .jpg request > Copy as cURL"
  echo "3. Extract the Cookie: header value"
  echo "4. Re-run with: COOKIE='<paste here>' bash download-catalogue-images.sh"
fi
