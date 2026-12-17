# 송내고등학교 정보 동아리 알파 · 샌드위치 게임

이 지침은 저장소 전체에 적용한다. 작년 축제 게임의 디자인을 유지하면서 동아리에서 정한 이미지, 아이템, 기능을 반영한다. 작업 설명과 검증 결과는 한국어로 작성한다.

## 디자인과 작업 범위

- 동아리에서 논의 중인 아이디어는 구현 요청이 들어온 뒤에 반영한다.
- 화면을 수정하기 전에 기존 모습을 기록한다. 요청한 부분 외에는 배치, 색상, 글꼴, 여백, 조작 방식을 유지한다.
- 이미지를 교체할 때는 표시 크기, 가로세로 비율, 투명 영역, 기준점을 확인한다. 새 아이템은 기존 아이템의 그림체와 화면상 크기에 맞춘다.

## 파일을 수정하기 전에

루트에는 웹 배포본이 있고, `game/`에는 작년 배포본에서 복원한 Godot 4.5 프로젝트가 있다. 편집할 때는 `game/project.godot`을 연다.

| 파일 | 용도 |
| --- | --- |
| `game/tscns/`, `game/script/` | 장면과 게임 규칙. 충돌 효과는 `main.gd`, 이동과 그림은 `object.gd`, 점프는 `bread.gd`에서 처리 |
| `game/assets/` | 재료, 소스, 빵에 바른 모습, 아이템, 장애물 이미지 |
| `index.html` | 게임 캔버스, 로딩 화면, 엔진 실행 설정 |
| `sandwich.png` | 로딩 화면 이미지(800×600) |
| `sandwich.icon.png`, `sandwich.apple-touch-icon.png` | 브라우저 및 홈 화면 아이콘(각 180×180) |
| `sandwich.pck` | 게임 장면, 스크립트, 리소스를 묶은 데이터 |
| `sandwich.js`, `sandwich.wasm`, `sandwich.audio.*.js` | Godot 웹 실행 파일과 오디오 처리 코드 |

- 게임 속 재료 그림을 바꿀 때는 원본 프로젝트에서 해당 아이템이 참조하는 리소스를 찾는다. 루트의 `sandwich.png`를 바꾸면 로딩 화면이 바뀐다.
- 아이템이나 규칙을 추가할 때는 `game/`에서 수정한 뒤 웹용으로 다시 내보낸다. 생성된 엔진 코드와 바이너리는 직접 편집하지 않는다.
- 다시 내보낼 때는 기존 `index.html`의 변경 사항을 비교하고, `GODOT_CONFIG.fileSizes`의 값이 새 `.pck`와 `.wasm`의 실제 바이트 수와 일치하는지 확인한다.

## 로컬 실행과 검증

게임을 수정했다면 저장소 루트에서 Godot 4.5로 아래 명령을 실행한다. `godot`은 로컬 실행 파일 경로로 대체할 수 있다. 내보낸 뒤 `index.html`의 `sandwich.pck` 크기를 갱신한다.

```powershell
godot --headless --path game --import
godot --headless --fixed-fps 60 --path game --script "$PWD\tests\obstacles.gd"
godot --headless --path game --export-pack Web "$PWD\sandwich.pck"
```

저장소 루트에서 다음 명령을 실행하고 브라우저로 <http://127.0.0.1:8000/>을 연다. 서버는 `Ctrl+C`로 종료한다.

```powershell
python -m http.server 8000 --bind 127.0.0.1
```

1. 게임을 수정했다면 로딩 화면이 사라지고 게임이 시작되는지 확인한다. 브라우저 개발자 도구에서 파일 요청 실패와 실행 오류를 확인한다.
2. 변경한 기능과 기존 조작을 한 판 플레이하며 확인한다. 화면을 수정했다면 같은 창 크기에서 작업 전후를 비교한다.
3. `git status --short`와 `git diff --stat`으로 변경 범위를 확인한다. 실제로 검증한 항목과 확인하지 못한 항목을 구분해 보고한다.

## 저장소 관리

`origin`은 [알파 축제 저장소](https://github.com/ProgrammingYJ/alpha-sandwich), `upstream`은 작년 [원본 저장소](https://github.com/eric1250/sandwich_game)다. 푸시하기 전에 `git remote -v`로 대상을 확인하고 축제 작업은 `origin`에 올린다.
