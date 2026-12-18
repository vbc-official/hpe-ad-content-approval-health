import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
