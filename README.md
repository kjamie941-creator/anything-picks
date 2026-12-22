# 추천템 링크 허브 (`hub/`)

쇼츠로 유입된 시청자가 **채널 프로필 첫 번째 링크**를 눌렀을 때 열리는 모바일용 초경량 정적 페이지입니다.
유튜브 쇼츠는 댓글·설명란의 외부 URL 클릭이 막혀 있어, 제휴 구매 동선을 이 페이지 한 곳으로 모읍니다.
한국어 모드는 **쿠팡**, 일본어 모드는 **Amazon Japan(amazon.co.jp) · 楽天市場(search.rakuten.co.jp)** 버튼을 보여 줍니다.
영어권/글로벌 구매용 **Amazon.com(amazon.com)** 짧은 보조 링크(`Amazon.com (Global)`)도 두 모드 모두 카드 하단에 조용한 점선 버튼 한 줄로만 표시됩니다(`buy_urls.amazon_us`, 영어 정보가 있는 항목만).

- 한국어: `https://<배포주소>/` 또는 `?lang=ko` — **무엇이든 추천템 모음**
- 일본어: `https://<배포주소>/?lang=ja` — **なんでも おすすめアイテム**

## 구성

| 파일 | 역할 |
|---|---|
| `index.html` | 단일 파일 페이지 (인라인 CSS·JS, 외부 라이브러리·폰트 요청 없음). `items.json`을 읽어 카드를 그립니다. |
| `items.json` | 상품 목록. **배열 맨 앞(0번)이 최신 상품**이며 페이지 맨 위에 표시됩니다. |
| `img/<topic id>.webp` | 상품 카드 썸네일 (4:3, ~30KB). |
| `vercel.json` | `items.json`·`index.html` 캐시 재검증 헤더. |

- 상단 고정: 브랜드 → 제목 → **대가성 문구 배너** → 상품 카드.
  - ko: `PR · 쿠팡 파트너스` / 쿠팡 파트너스 고지
  - ja: `PR · Amazonアソシエイト・楽天アフィリエイト` / Amazon アソシエイト + 楽天アフィリエイト 고지
- 각 카드: 썸네일 + `최신` 배지 → 상품명 → 가격·평점 → 한 줄 설명 → 포인트 3개 → **구매 버튼** → 해당 쇼츠 링크.
  - ko: 쿠팡 버튼 1개 (`buy_urls.ko`)
  - ja: `Amazonで見る` + `楽天市場で見る` 버튼 나란히 (`buy_urls.amazon_jp` / `buy_urls.rakuten`)
  - 공통(ko·ja): 쇼츠 링크 아래에 조용한 점선 버튼 `🌐 Amazon.com (Global)` + 영어 고지 한 줄 (`buy_urls.amazon_us`)
- 공정위 문구는 페이지 상단 배너와 `factory.py`가 메타데이터(설명란)에 넣는 문구를 그대로 사용합니다.

## 새 상품 자동 추가 (factory.py)

`factory.py`는 쇼츠 메타데이터를 만들 때(`--metadata-only` 포함) `update_hub_items()`로
`hub/items.json`을 자동 갱신합니다.

1. `topics/<id>.json`의 `hub` 블록(아래)과 `coupang` 링크로 항목을 만듭니다.
2. `items.json`에 없는 `id`면 **맨 위(0번)에 추가**, 이미 있으면 제자리에서 갱신합니다.
3. `output/<id>/upload_record.json`이 있으면 `ko`/`ja` 쇼츠 URL(`shortsUrl` 또는 `videoId`)을 자동으로 채웁니다.
4. 썸네일은 `hub` 블록의 `thumb` → `hub/img/<id>.webp|jpg|png` → (없으면) 유튜브 썸네일 순으로 정합니다.

```json
"hub": {
  "name_ko": "상품명 (한국어)",  "name_ja": "商品名（日本語）",
  "price_ko": "47,900원",       "price_ja": "47,900ウォン",
  "note_ko": "로켓배송 · 평점 4.8", "note_ja": "ロケット配送・評価4.8",
  "tagline_ko": "한 줄 설명",    "tagline_ja": "ひとこと説明",
  "points_ko": ["포인트1", "포인트2", "포인트3"],
  "points_ja": ["ポイント1", "ポイント2", "ポイント3"],
  "thumb": "img/<id>.webp"
}
```

`hub` 블록을 비워 두어도 `coupang.product_name_ko/_ja`와 제목으로 대체되어 항목이 추가됩니다.
썸네일은 `hub/img/<id>.webp`로 직접 넣으면 됩니다(예: 4:3 크롭, 756×567, WebP 품질 80).

### 제휴 링크 슬롯 (`buy_urls`)

`build_hub_item()`은 기존 `buy_url`(한국어 = 쿠팡, 구버전 호환)과 함께 언어별 `buy_urls`를 넣습니다.

```json
"buy_url": "https://www.coupang.com/vp/products/...",
"buy_urls": {
  "ko": "https://www.coupang.com/vp/products/...",
  "amazon_jp": "https://www.amazon.co.jp/s?k=<검색어>",
  "amazon_us": "https://www.amazon.com/s?k=<영어 검색어>",
  "rakuten": "https://hb.afl.rakuten.co.jp/hgc/5b52313f.13b5313b.5b523140.671db230/?pc=<encoded search.rakuten.co.jp URL>"
}
```

- `amazon_jp`: `topics/<id>.json → amazon_jp.affiliate_url` → `product_url` → `asin` → `search_keywords_ja[0]` 순. `AMAZON_JP_TAG`(또는 `config.json → amazon_jp.tag`)가 있으면 amazon.co.jp URL 에 `?tag=...`를 자동 부착합니다.
- `amazon_us`: `topics/<id>.json → amazon_us.affiliate_url` → `product_url` → `asin` → `search_keywords_en[0]` 순. `AMAZON_US_TAG`(또는 `config.json → amazon_us.tag`)가 있으면 amazon.com URL 에 `?tag=...`를 자동 부착합니다. 영어 키워드·상품 정보가 없으면 `buy_urls.amazon_us`를 넣지 않습니다.
- `rakuten`: `topics/<id>.json → rakuten.affiliate_url` → `product_url` → `search_keywords_ja[0]` 순. `affiliate_url`(楽天アフィリエイト管理画面で発行한 URL)은 그대로 쓰고, `product_url`·검색 URL 은 `config.json → rakuten.affiliate_id`(또는 `RAKUTEN_AFFILIATE_ID`)가 있으면 공식 hgc 링크 `https://hb.afl.rakuten.co.jp/hgc/<id>/?pc=<urlencoded target URL>`로 감쌉니다.
- 인덱스 페이지는 `buy_urls`가 없는 예전 항목이면 `buy_url`로 폴백합니다.

## 배포

- **현재 라이브 (GitHub Pages)**: 공개 저장소 `kjamie941-creator/anything-picks`(이 `hub/` 내용만 미러링) → `main` 루트에서 Pages 배포.
  - 한국어: https://kjamie941-creator.github.io/anything-picks/
  - 일본어: https://kjamie941-creator.github.io/anything-picks/?lang=ja
  - `hub/items.json`·썸네일·`index.html`을 고친 뒤 `bash hub/sync_to_github_pages.sh` 한 번으로 반영.
- **Vercel (선택)**: 프로젝트 `anything-picks`를 저장소 `kjamie941-creator/shorts-revenue-engine`의 **Root Directory = `hub`**로 Import하면 `https://anything-picks.vercel.app`로 배포되고, 이후 `main` 푸시마다 자동 배포. (새 프로젝트 첫 Import 때만 2단계 인증 6자리 코드 필요.)

## 채널 프로필 연결 (적용됨)

- `무엇이든` (`@무엇이든7`, `UCIF5tHiCzEs5a9yYelHDMdw`) → 링크 1번 「추천템 모음」 = https://kjamie941-creator.github.io/anything-picks/
- `なんでも` (`@nandemo_7`, `UCEtjWo8ikOcIxzRnrTgjxAQ`) → 링크 1번 「おすすめアイテム」 = https://kjamie941-creator.github.io/anything-picks/?lang=ja

## 로컬 미리보기

```bash
cd hub && python3 -m http.server 8080
# http://localhost:8080/  ·  http://localhost:8080/?lang=ja
```
