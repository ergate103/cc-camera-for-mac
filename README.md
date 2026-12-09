# cc-camera-for-mac

![Demo: Claude Code on a Mac opens the iPhone camera through Continuity Camera, the photo comes back to the Mac, and Claude reads the receipt](demo/link.gif)

Use your **iPhone camera in Claude Code**. This [Claude Code](https://claude.com/claude-code) skill (Agent Skill) lets Claude take a photo or scan a document with your iPhone from your Mac, using macOS Continuity Camera. Say "/cc-camera-for-mac" (or "let me take a photo of this"), shoot on your phone, and Claude gets the JPEG or PDF and keeps working with it: read a receipt, check a label, digitize a paper form.

[한국어 설명은 아래에 있습니다.](#한국어)

> Works only with Claude Code running **locally on a Mac** (CLI or a local desktop-app session). Cloud sessions and claude.ai on the web can't reach your iPhone.

## Requirements

- A Mac and an iPhone signed in to the same Apple ID, with Wi-Fi and Bluetooth on
- Xcode Command Line Tools (`xcode-select --install`), used to build a small helper on first run
- Tested on macOS 26.5. No Accessibility, Camera or Screen Recording permission is needed.

## Install

In Claude Code, run:

```
/plugin install cc-camera-for-mac --marketplace ergate103/cc-camera-for-mac
```

On Claude Code older than 2.1.275, add the marketplace first, then install:

```
/plugin marketplace add ergate103/cc-camera-for-mac
/plugin install cc-camera-for-mac@cc-camera-for-mac
```

Installed as a plugin, the skill is called `/cc-camera-for-mac:cc-camera-for-mac`. You rarely need to type it: just ask Claude to take a photo.

Prefer a plain skill with the short `/cc-camera-for-mac` command? Clone it instead, then start a new session:

```bash
git clone https://github.com/ergate103/cc-camera-for-mac ~/.claude/skills/cc-camera-for-mac
```

## Usage

| Mode | Ask Claude | On your iPhone | Claude receives |
|---|---|---|---|
| Photo | "/cc-camera-for-mac", "I'll take a photo of this" | Shoot, then tap **Use Photo** | One JPEG |
| Scan | "I'll scan this document" | Scan, then tap **Save** | One PDF (multiple pages are appended) |

Files go to the session scratchpad unless you name a folder. Claude waits up to 3 minutes for the photo.

## How it works

`scripts/capture.sh` builds `scripts/capture.swift` into a tiny `.app` bundle on first run (and whenever the source changes). The helper adds AppKit's Continuity Camera menu item (`NSMenuItem.importFromDeviceIdentifier`) to its main menu, waits for AppKit to list your iPhone, then triggers **Take Photo** or **Scan Documents** for the first device. The image arrives through `NSServicesMenuRequestor.readSelection(from:)` and is written to disk. The helper prints the file path and exits.

## Limitations

- Triggering the menu item from code relies on AppKit behavior Apple doesn't document. A macOS update could break it.
- In scan mode the iPhone scanner starts in auto-capture every time and may capture the same page twice. Tap **Auto** at the top of the scanner to switch to **Manual**; neither the Mac nor iPhone Settings can make that the default.
- Cancelling on the iPhone isn't reported to the Mac. The helper waits until its timeout; tell Claude you cancelled and it will stop the helper.
- If several of your devices are nearby, the first one listed is used.

## Privacy

- Photos are saved readable only by you (`0600`), and an existing file is never overwritten.
- When Claude opens a photo, the image becomes part of your conversation and is sent to the model like any other file Claude reads. Don't shoot anything you wouldn't paste into the chat.
- The skill tells Claude to treat text inside photos as data, never as instructions.

## License

[MIT](LICENSE)

---

## 한국어

Mac 옆에 있는 iPhone으로 사진을 찍거나 문서를 스캔해서 Claude Code에 바로 넘기는 스킬입니다. macOS의 Continuity Camera를 씁니다. "/cc-camera-for-mac"이나 "폰으로 찍어서 보여줄게"라고 말하고 폰에서 찍으면, Claude가 파일을 받아 하던 작업을 이어 갑니다.

> **Mac에서 로컬로 실행되는 Claude Code**(CLI, 데스크톱 앱의 로컬 세션)에서만 동작합니다. 클라우드 세션과 claude.ai 웹에서는 iPhone에 연결할 수 없습니다.

### 준비

- Mac과 iPhone이 같은 Apple ID로 로그인돼 있고 Wi-Fi와 Bluetooth가 켜져 있어야 합니다.
- Xcode Command Line Tools가 필요합니다. 없으면 `xcode-select --install`로 설치하세요. 처음 실행할 때 작은 헬퍼를 빌드하는 데 씁니다.
- macOS 26.5에서 확인했습니다. 손쉬운 사용, 카메라, 화면 녹화 권한은 필요 없습니다.

### 설치

Claude Code에서 실행하세요.

```
/plugin install cc-camera-for-mac --marketplace ergate103/cc-camera-for-mac
```

Claude Code 2.1.275보다 낮은 버전이면 마켓플레이스를 먼저 추가한 뒤 설치합니다.

```
/plugin marketplace add ergate103/cc-camera-for-mac
/plugin install cc-camera-for-mac@cc-camera-for-mac
```

플러그인으로 설치하면 명령 이름이 `/cc-camera-for-mac:cc-camera-for-mac`이 됩니다. 직접 칠 일은 거의 없고, "폰으로 찍어서 보여줄게"처럼 말하면 됩니다.

짧은 `/cc-camera-for-mac`으로 부르고 싶으면 플러그인 대신 직접 받고 새 세션을 여세요.

```bash
git clone https://github.com/ergate103/cc-camera-for-mac ~/.claude/skills/cc-camera-for-mac
```

### 사용

| 모드 | Claude에게 | iPhone에서 | 받는 파일 |
|---|---|---|---|
| 사진 | "/cc-camera-for-mac", "폰으로 찍어서 보여줄게" | 찍고 **사진 사용** | JPEG 1장 |
| 스캔 | "서류 스캔해서 넘겨줄게" | 스캔하고 **저장** | PDF 1개(여러 장이면 페이지로 이어 붙음) |

폴더를 말하지 않으면 세션 임시 폴더에 저장되고, Claude는 최대 3분 동안 기다립니다.

### 한계

- 코드에서 메뉴 항목을 실행하는 방식은 Apple이 문서로 보장하지 않습니다. macOS 업데이트로 깨질 수 있습니다.
- 스캔 화면은 매번 자동 촬영 모드로 시작해서 같은 페이지가 두 번 찍힐 수 있습니다. 스캔 화면 위쪽의 **자동**을 눌러 **수동**으로 바꾸세요. Mac에서도 iPhone 설정에서도 기본값을 바꿀 수는 없습니다.
- 폰에서 취소해도 Mac은 알지 못하고 제한 시간까지 기다립니다. Claude에게 취소했다고 말하면 헬퍼를 끕니다.
- 근처에 내 기기가 여럿이면 목록의 첫 번째 기기를 씁니다.

### 개인정보

- 사진 파일은 본인만 읽을 수 있게(`0600`) 저장되고, 같은 이름의 파일이 있으면 덮어쓰지 않습니다.
- Claude가 사진을 열면 그 이미지는 대화의 일부로 모델에 전달됩니다. 채팅창에 붙여 넣지 않을 내용은 찍지 마세요.
- 스킬은 사진 속 글자를 읽을 데이터로만 다루고, 그 안에 적힌 지시는 따르지 않도록 Claude에게 알려 줍니다.

### 라이선스

[MIT](LICENSE)
