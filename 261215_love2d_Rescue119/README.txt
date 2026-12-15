119 꼬마 구조대 | Windows 10 · LÖVE 11.5

첫 현장에서는 오른쪽, 위, 위로 이동한 뒤 오른쪽으로 가세요.
토끼 친구 옆에서 시민 쪽 방향키를 한 번 누르면 제자리에서 동행을 시작합니다.
한 번에 한 명만 데려갈 수 있습니다. 초록색 출구로 돌아오면 자동으로 구조됩니다.

방향키 / WASD / 상하좌우 칸 클릭으로 행동합니다.
이동, 문 열기, 동행은 각각 행동력 1, 방수는 행동력 2와 물 1회를 씁니다.
문 열기와 방수 후에는 같은 방향을 다시 눌러 이동합니다.
행동력 4를 다 쓰거나 Space를 누르면 턴이 끝납니다.
불은 매 턴 상하좌우 가연성 바닥과 시민 칸으로 한 칸씩 동시에 번집니다.
시민을 데려간 자리도 가연성입니다. 느낌표가 있는 칸에 시민이나 소방관이 남으면 실패합니다.
Z 되돌리기 / R 재시작 / 1~5 현장 선택 / Enter 성공 후 다음 현장

개발 안내
main.lua는 LÖVE 콜백을 src/app.lua에 연결합니다.
src/app.lua에서 시작 처리와 화면 호출을 관리합니다.
src/input.lua에서 키보드 및 마우스 입력을 처리합니다.
src/game/session.lua에서 현재 상태와 되돌리기 기록을 관리합니다.
src/game/rules.lua에서 행동 비용, 이동, 화재 확산과 승패를 결정합니다.
src/view/board.lua에서 지도를 그립니다.
src/view/art.lua에서 곰, 토끼, 불, 별을 그립니다.
src/view/effects.lua에서 물방울과 별 효과를 그립니다.
src/view/screen.lua에서 화면과 상태창을 그립니다.
src/view/layout.lua에서 창 배율과 클릭 좌표를 계산합니다.
src/view/style.lua에서 색상, 글꼴 표시와 기본 도형을 관리합니다.
conf.lua에서 창 설정을 변경합니다.

리소스 교체 후에는 게임을 다시 시작하세요.
data/assets.lua에 파일 경로를 등록하고 src/core/assets.lua에서 읽어 재사용합니다.
다음 네 파일은 선택 사항입니다. 아래 이름으로 넣으면 자동으로 사용합니다.
assets/images/characters/firefighter.png  소방관
assets/images/characters/citizen.png      시민
assets/audio/music/theme.ogg              반복 배경음악
assets/audio/sfx/rescue.wav               한 명을 출구로 데려올 때 재생
캐릭터는 투명 배경 PNG를 권장합니다. 긴 변을 46픽셀에 맞춥니다.
assets/images/tiles와 ui는 추후 사용할 폴더입니다. 새 종류의 이미지를 쓰려면
data/assets.lua에 예를 들어 wall = "images/tiles/wall.png", 를 추가하고
src/view/board.lua에서 assets.image("wall")로 불러와 그리세요.
기본 글꼴 assets/fonts/font.ttf는 필수입니다. 다른 한글 폰트로 교체할 수 있습니다.
나눔고딕 Bold 라이선스는 assets/fonts/OFL.txt에 있습니다.

지도 편집
data/levels.lua에서 이름, 턴 제한, 물, 안내문과 8줄 지도를 편집할 수 있습니다.
각 줄은 8글자로 유지하고 가장자리는 모두 #으로 막아 주세요.
# 벽  . 바닥  + 가연성  D 문  F 불  C 시민  E 출구 겸 시작점 한 곳

