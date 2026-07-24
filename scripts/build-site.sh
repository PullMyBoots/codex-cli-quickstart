#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
site_dir="$root_dir/site"
temp_content="$(mktemp)"
video_cdn_base_url="${VIDEO_CDN_BASE_URL:-}"
trap 'rm -f "$temp_content"' EXIT

# When VIDEO_CDN_BASE_URL is set, keep the source Markdown portable while
# publishing all webpage video requests through the configured CDN domain.
if [[ -n "$video_cdn_base_url" ]]; then
  video_cdn_base_url="${video_cdn_base_url%/}"
fi

pandoc "$root_dir/codex-cli-quickstart.md" \
  --from=gfm+raw_html \
  --to=html5 \
  | sed \
      -e 's#src="images/#src="assets/images/#g' \
      -e 's#href="images/#href="assets/images/#g' \
      -e 's#assets/images/\([^"]*\)\.mov#assets/media/\1.mp4#g' \
      -e 's#type="video/quicktime"#type="video/mp4"#g' \
  > "$temp_content"

if [[ -n "$video_cdn_base_url" ]]; then
  sed -i.bak \
    -e "s#src=\"assets/media/#src=\"${video_cdn_base_url}/#g" \
    -e "s#href=\"assets/media/#href=\"${video_cdn_base_url}/#g" \
    "$temp_content"
  rm -f "${temp_content}.bak"
fi

awk -v content="$temp_content" '
  /<!-- ARTICLE_CONTENT -->/ {
    while ((getline line < content) > 0) print line
    close(content)
    next
  }
  { print }
' "$site_dir/index.template.html" > "$site_dir/index.html"

mkdir -p "$site_dir/assets/images" "$site_dir/assets/media"
cp "$root_dir"/images/*.png "$site_dir/assets/images/"
cp "$root_dir"/public/media/*.mp4 "$site_dir/assets/media/"
cp "$root_dir/codex-cli-quickstart.md" "$site_dir/codex-cli-quickstart.md"
