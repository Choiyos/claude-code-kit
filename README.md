# Claude Code Kit

> Claude Code 플러그인 하나로 전문 에이전트 + 작업 기억 + 품질 검사 시스템을 일괄 설치

## 이게 뭔가요?

Claude Code를 "그냥 사용"하면 50점, **시스템을 구축하면 95점**이라는 철학에서 출발했습니다.
이 킷은 4가지 시스템을 하나의 플러그인으로 제공합니다:

| # | 시스템 | 해결하는 문제 | 구현 |
|---|--------|-------------|------|
| 1 | **자동 매뉴얼** | AI가 매뉴얼 안 봄 | 스킬 description으로 네이티브 자동 호출 |
| 2 | **작업 기억** | 컨텍스트 리셋 시 기억 소실 | dev-docs + PreCompact 자동 저장 |
| 3 | **자동 품질 검사** | "다 했습니다" 거짓말 | PostToolUse 추적 + Stop 에러 체크 |
| 4 | **전문 에이전트** | 한 명이 다 하면 비효율 | 8종 범용 에이전트 (모델 최적화 + 영구 메모리) |

## 설치

```bash
# 방법 1: 로컬 폴더에서
claude plugin install --source local /path/to/claude-code-kit

# 방법 2: GitHub에서
claude plugin install --source github our-team/claude-code-kit

# (선택) rules 설치 — 없어도 동작하지만, 있으면 Claude가 킷을 더 잘 활용합니다
cp -r /path/to/claude-code-kit/rules/* ~/.claude/rules/
```

## 삭제

```bash
claude plugin remove claude-code-kit

# (선택) rules 제거
rm ~/.claude/rules/kit-overview.md ~/.claude/rules/error-handling.md ~/.claude/rules/dev-docs-guide.md
```

## 일시 중지 / 재개

```bash
claude plugin disable claude-code-kit   # 끄기
claude plugin enable claude-code-kit    # 켜기
```

## 포함된 것들

### 에이전트 8종

| 에이전트 | 모델 | 용도 |
|---------|------|------|
| `plan-reviewer` | sonnet | 개발 계획 리뷰 |
| `web-research-specialist` | sonnet | 인터넷 리서치, 디버깅 |
| `documentation-architect` | sonnet | 문서화 |
| `refactor-planner` | sonnet | 리팩토링 계획 수립 |
| `code-architecture-reviewer` | opus | 코드 리뷰 |
| `code-refactor-master` | opus | 리팩토링 실행 |
| `auto-error-resolver` | opus | 빌드 에러 자동 수정 |
| `frontend-error-fixer` | opus | 프론트엔드 에러 수정 |

모든 에이전트는 `memory: user` — 이전 대화에서 학습한 내용을 기억합니다.

### 스킬 / 커맨드

| 커맨드 | 설명 |
|--------|------|
| `/dev-docs [작업명]` | 구조화된 작업 문서 생성 (plan + context + tasks) |
| `/dev-docs-update` | 현재 진행 상황으로 dev-docs 업데이트 |
| `/health-check` | 킷 설치 상태 점검 |
| `skill-developer` | 새 스킬 만드는 법 가이드 (자동 활성화) |

### 자동 훅 4개

| 이벤트 | 동작 |
|--------|------|
| **PostToolUse** | 파일 수정 시 이력 기록 + 빌드 커맨드 자동 감지 |
| **Stop** | 수정된 파일의 에러 핸들링 체크 (부드러운 리마인더) |
| **PreCompact** | 컨텍스트 압축 전 dev-docs 자동 업데이트 |
| **SessionEnd** | 7일 이상 된 캐시 자동 정리 |

## 사용법

### 복잡한 작업 시작할 때

```
/dev-docs implement-user-auth
```
→ `dev/active/implement-user-auth/` 에 plan, context, tasks 3파일 생성

### 작업 중 진행 상황 저장

```
/dev-docs-update
```
→ 컨텍스트 압축 전에 자동으로도 실행됩니다

### 에이전트 활용

```
이 코드를 리뷰해줘     → code-architecture-reviewer 자동 위임
리팩토링 계획 세워줘   → refactor-planner 자동 위임
빌드 에러 고쳐줘       → auto-error-resolver 자동 위임
```

### 설치 상태 확인

```
/health-check
```

## 기술 스택 무관

이 킷은 어떤 프로젝트에서든 동작합니다:
- Node.js / TypeScript / JavaScript
- Python / Django / FastAPI
- Rust / Cargo
- Go
- Java (Maven / Gradle)
- Ruby / Rails
- .NET / C#
- C/C++ (Make / CMake)

프로젝트 마커(package.json, Cargo.toml 등)를 자동 감지합니다.

## 구조

```
claude-code-kit/
├── .claude-plugin/plugin.json    # 플러그인 매니페스트
├── hooks/hooks.json              # 4개 훅 정의
├── agents/                       # 8종 범용 에이전트
├── skills/                       # 4종 스킬/커맨드
├── scripts/                      # 훅 실행 스크립트
├── rules/                        # (별도 설치) Claude 컨텍스트 규칙
├── examples/                     # 참고용 예제
└── templates/                    # 빈 템플릿
```

## 커스텀

### 프로젝트별 에이전트 추가

프로젝트 `.claude/agents/`에 .md 파일 추가

### 프로젝트별 스킬 추가

프로젝트 `.claude/skills/[name]/SKILL.md` 생성 (skill-developer 스킬이 가이드)

### 프로젝트별 훅 추가

프로젝트 `.claude/settings.json`의 hooks에 추가

## 참고

- [원본 영감](https://github.com/diet103/claude-code-infrastructure-showcase) — Reddit "Claude Code is a Beast"
- [Anthropic 공식 문서](https://docs.anthropic.com/en/docs/claude-code) — Claude Code 문서
