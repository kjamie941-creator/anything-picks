# 추천템 링크 허브 (`hub/`)

쇼츠로 유입된 시청자가 **채널 프로필 첫 번째 링크**를 눌렀을 때 열리는 모바일용 초경량 정적 페이지입니다.
유튜브 쇼츠는 댓글·설명란의 외부 URL 클릭이 막혀 있어, 쿠팡 파트너스 구매 동선을 이 페이지 한 곳으로 모읍니다.

- 한국어: `https://<배포주소>/` 또는 `?lang=ko` — **무엇이든 추천템 모음**
- 일본어: `https://<배포주소>/?lang=ja` — **なんでも おすすめアイテム**

## 구성

| 파일 | 역할 |
|---|---|
| `index.html` | 단일 파일 페이지 (인라인 CSS·JS, 외부 라이브러리·폰트 요청 없음). `items.json`을 읽어 카드를 그립니다. |
| `items.json` | 상품 목록. **배열 맨 앞(0번)이 최신 상품**이며 페이지 맨 위에 표시됩니다. |
| `img/<topic id>.webp` | 상품 카드 썸네일 (4:3, ~30KB). |
| `vercel.json` | `items.json`·`index.html` 캐시 재검증 헤더. |

- 상단 고정: 브랜드 → 제목 → **공정위(쿠팡 파트너스) 대가성 문구 배너** → 상품 카드.
- 각 카드: 썸네일 + `최신` 배지 → 상품명 → 가격·평점 → 한 줄 설명 → 포인트 3개 → **눈에 띄는 구매 버튼(쿠팡 파트너스 링크)** → 해당 쇼츠 링크.
- 공정위 문구는 페이지 상단 배너와 `factory.py`가 메타데이터(설명란·캡션·고정댓글)에 넣는 문구를 그대로 사용합니다.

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
