#!/usr/bin/env python3
"""Python runner and input validator for hpe-ad-content-approval-health."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "355",
  "slug": "hpe-ad-content-approval-health",
  "title": "Xin Giấy xác nhận nội dung quảng cáo mỹ phẩm, TPCN và dịch vụ khám chữa bệnh",
  "description": "Soạn thảo kịch bản, ấn phẩm và hồ sơ xin Giấy xác nhận nội dung quảng cáo cho mỹ phẩm, thực phẩm bảo vệ sức khỏe và dịch vụ khám bệnh, chữa bệnh, đảm bảo đúng quy định pháp luật và tránh từ ngữ cấm.",
  "category": "Y tế, Dược, Mỹ phẩm, TPCN & Giáo dục",
  "language": "vi",
  "nd30Compliant": true,
  "inputsRequired": [
    {
      "field": "Giấy phép sản phẩm/dịch vụ gốc",
      "detail": "Phiếu công bố mỹ phẩm, Giấy tiếp nhận đăng ký TPCN hoặc Giấy phép hoạt động khám bệnh, chữa bệnh còn hiệu lực."
    },
    {
      "field": "Ma-két hoặc Kịch bản quảng cáo",
      "detail": "File thiết kế hình ảnh (báo in, banner, tờ rơi) hoặc kịch bản chi tiết (lời thoại, hình ảnh, âm thanh) đối với video/TVC/radio."
    },
    {
      "field": "Tài liệu chứng minh (nếu có)",
      "detail": "Tài liệu khoa học chứng minh các tuyên bố bổ sung không có sẵn trong bản công bố (nếu quảng cáo có nêu chỉ số)."
    },
    {
      "field": "Thông tin đơn vị đứng tên quảng cáo",
      "detail": "Giấy ĐKKD và văn bản ủy quyền thực hiện quảng cáo nếu đơn vị chạy quảng cáo khác với đơn vị đứng tên công bố."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm tra ranh giới nội dung và loại bỏ từ ngữ cấm",
      "actions": [
        "Đối chiếu từng câu chữ trong kịch bản/ma-két với nội dung đã được duyệt trên Phiếu công bố (mỹ phẩm), Bản công bố (TPCN) hoặc Danh mục kỹ thuật (phòng khám).",
        "Loại bỏ tuyệt đối các từ ngữ bị cấm: 'nhất', 'duy nhất', 'tốt nhất', 'số 1', hình ảnh bác sĩ/nhân viên y tế khuyên dùng (với TPCN), thư cảm ơn bệnh nhân để quảng cáo."
      ]
    },
    {
      "stepTitle": "Bổ sung thông tin bắt buộc trên ấn phẩm quảng cáo",
      "actions": [
        "Đảm bảo ma-két TPCN có đầy đủ tên sản phẩm, tên/địa chỉ tổ chức công bố, tác dụng chính và khuyến cáo 'Thực phẩm này không phải là thuốc...' (đọc rõ trên video).",
        "Đảm bảo quảng cáo mỹ phẩm có tên mỹ phẩm, tính năng công dụng, tên/địa chỉ đơn vị chịu trách nhiệm đưa sản phẩm ra thị trường; phòng khám có số GPHĐ và địa chỉ."
      ]
    },
    {
      "stepTitle": "Đóng gói hồ sơ và xác định cơ quan tiếp nhận",
      "actions": [
        "Hoàn thiện Đơn đề nghị xác nhận nội dung quảng cáo (Phụ lục 01 Thông tư 09/2015/TT-BYT) kèm 02 bản ma-két/kịch bản đóng dấu giáp lai.",
        "Nộp hồ sơ tại Cục ATTP (với TPCN), Sở Y tế (với mỹ phẩm và dịch vụ khám chữa bệnh thuộc thẩm quyền Sở) hoặc Cục Quản lý Khám chữa bệnh (với bệnh viện thuộc Bộ)."
      ]
    },
    {
      "stepTitle": "Theo dõi thẩm định và sửa đổi theo yêu cầu",
      "actions": [
        "Theo dõi thời hạn xử lý (thông thường 10 ngày làm việc kể từ ngày nhận đủ hồ sơ hợp lệ) và tiếp nhận công văn yêu cầu chỉnh sửa nếu có.",
        "Cắt gọt hoặc điều chỉnh lại ma-két/kịch bản đúng điểm góp ý của hội đồng thẩm định và nộp bổ sung."
      ]
    },
    {
      "stepTitle": "Lưu trữ Giấy xác nhận và kiểm soát triển khai thực tế",
      "actions": [
        "Cấp mã Giấy xác nhận nội dung quảng cáo cho team Marketing/Agency; mọi ấn phẩm chạy thực tế phải khớp 100% nội dung đã được duyệt.",
        "Thiết lập quy trình kiểm duyệt nội bộ trước khi đăng bài KOL/KOC để tránh lỗi quảng cáo thổi phồng công dụng ngoài phạm vi giấy phép."
      ]
    }
  ],
  "rules": [
    "Nguyên tắc đồng nhất 100%: Không được quảng cáo bất kỳ công dụng nào nằm ngoài nội dung đã ghi trên Phiếu công bố / Giấy phép hoạt động đã cấp.",
    "Quy tắc âm thanh video TPCN: Câu khuyến cáo 'Thực phẩm này không phải là thuốc và không có tác dụng thay thế thuốc chữa bệnh' phải được đọc rõ ràng và hiển thị trên màn hình.",
    "Cấm sử dụng hình ảnh, trang phục, tên, thư tín của các đơn vị, cơ sở y tế, bác sĩ, dược sĩ để quảng cáo thực phẩm bảo vệ sức khỏe (Điều 27 Nghị định 15/2018/NĐ-CP)."
  ],
  "pitfalls": [
    "Thuê KOL/KOC hoặc bác sĩ review sản phẩm TPCN trên mạng xã hội nói quá công dụng 'chữa dứt điểm', vi phạm nghiêm trọng Nghị định 15 và Nghị định 38.",
    "Chạy quảng cáo trước khi được cấp Giấy xác nhận nội dung quảng cáo hoặc tự ý chỉnh sửa hình ảnh/chữ viết khác với bản ma-két đã duyệt.",
    "Dùng các từ so sánh nhất ('hiệu quả nhất', 'hàng đầu') mà không có tài liệu hợp pháp chứng minh theo Luật Quảng cáo."
  ],
  "checklist": [
    "Bảng kiểm duyệt nội dung kịch bản/ma-két quảng cáo (Compliance Checklist) đã loại bỏ từ ngữ cấm.",
    "Đơn đề nghị xác nhận nội dung quảng cáo theo đúng mẫu Thông tư 09/2015/TT-BYT.",
    "Bộ ma-két thiết kế hoặc kịch bản video/audio hoàn chỉnh có đầy đủ câu khuyến cáo bắt buộc.",
    "Giấy xác nhận nội dung quảng cáo đã được cấp và hướng dẫn sử dụng cho đội ngũ Marketing/KOL."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
