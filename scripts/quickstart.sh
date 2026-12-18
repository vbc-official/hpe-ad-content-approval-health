#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="355"
SKILL_SLUG="hpe-ad-content-approval-health"
REPO_URL="https://github.com/vbc-official/hpe-ad-content-approval-health.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Giấy phép sản phẩm/dịch vụ gốc" "Phiếu công bố mỹ phẩm, Giấy tiếp nhận đăng ký TPCN hoặc Giấy phép hoạt động khám bệnh, chữa bệnh còn hiệu lực."
  printf '  - %s: %s\n' "Ma-két hoặc Kịch bản quảng cáo" "File thiết kế hình ảnh (báo in, banner, tờ rơi) hoặc kịch bản chi tiết (lời thoại, hình ảnh, âm thanh) đối với video/TVC/radio."
  printf '  - %s: %s\n' "Tài liệu chứng minh (nếu có)" "Tài liệu khoa học chứng minh các tuyên bố bổ sung không có sẵn trong bản công bố (nếu quảng cáo có nêu chỉ số)."
  printf '  - %s: %s\n' "Thông tin đơn vị đứng tên quảng cáo" "Giấy ĐKKD và văn bản ủy quyền thực hiện quảng cáo nếu đơn vị chạy quảng cáo khác với đơn vị đứng tên công bố."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng kiểm duyệt nội dung kịch bản/ma-két quảng cáo (Compliance Checklist) đã loại bỏ từ ngữ cấm."
  printf '%s\n' "2. [ ] Đơn đề nghị xác nhận nội dung quảng cáo theo đúng mẫu Thông tư 09/2015/TT-BYT."
  printf '%s\n' "3. [ ] Bộ ma-két thiết kế hoặc kịch bản video/audio hoàn chỉnh có đầy đủ câu khuyến cáo bắt buộc."
  printf '%s\n' "4. [ ] Giấy xác nhận nội dung quảng cáo đã được cấp và hướng dẫn sử dụng cho đội ngũ Marketing/KOL."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
