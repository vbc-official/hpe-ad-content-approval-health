<#
.SYNOPSIS
PowerShell runner for standalone skill repository hpe-ad-content-approval-health.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/hpe-ad-content-approval-health'
)

$ErrorActionPreference = 'Stop'
$SkillId = '355'
$SkillSlug = 'hpe-ad-content-approval-health'
$RepoUrl = 'https://github.com/vbc-official/hpe-ad-content-approval-health.git'

$RequiredInputs = @(
    @{ Field = 'Giấy phép sản phẩm/dịch vụ gốc'; Detail = 'Phiếu công bố mỹ phẩm, Giấy tiếp nhận đăng ký TPCN hoặc Giấy phép hoạt động khám bệnh, chữa bệnh còn hiệu lực.' },
    @{ Field = 'Ma-két hoặc Kịch bản quảng cáo'; Detail = 'File thiết kế hình ảnh (báo in, banner, tờ rơi) hoặc kịch bản chi tiết (lời thoại, hình ảnh, âm thanh) đối với video/TVC/radio.' },
    @{ Field = 'Tài liệu chứng minh (nếu có)'; Detail = 'Tài liệu khoa học chứng minh các tuyên bố bổ sung không có sẵn trong bản công bố (nếu quảng cáo có nêu chỉ số).' },
    @{ Field = 'Thông tin đơn vị đứng tên quảng cáo'; Detail = 'Giấy ĐKKD và văn bản ủy quyền thực hiện quảng cáo nếu đơn vị chạy quảng cáo khác với đơn vị đứng tên công bố.' }
)
$Checklist = @(
    'Bảng kiểm duyệt nội dung kịch bản/ma-két quảng cáo (Compliance Checklist) đã loại bỏ từ ngữ cấm.',
    'Đơn đề nghị xác nhận nội dung quảng cáo theo đúng mẫu Thông tư 09/2015/TT-BYT.',
    'Bộ ma-két thiết kế hoặc kịch bản video/audio hoàn chỉnh có đầy đủ câu khuyến cáo bắt buộc.',
    'Giấy xác nhận nội dung quảng cáo đã được cấp và hướng dẫn sử dụng cho đội ngũ Marketing/KOL.'
)

$WorkflowSteps = @(
    @{ Step = 'Kiểm tra ranh giới nội dung và loại bỏ từ ngữ cấm'; Actions = @('Đối chiếu từng câu chữ trong kịch bản/ma-két với nội dung đã được duyệt trên Phiếu công bố (mỹ phẩm), Bản công bố (TPCN) hoặc Danh mục kỹ thuật (phòng khám).', 'Loại bỏ tuyệt đối các từ ngữ bị cấm: ''nhất'', ''duy nhất'', ''tốt nhất'', ''số 1'', hình ảnh bác sĩ/nhân viên y tế khuyên dùng (với TPCN), thư cảm ơn bệnh nhân để quảng cáo.') },
    @{ Step = 'Bổ sung thông tin bắt buộc trên ấn phẩm quảng cáo'; Actions = @('Đảm bảo ma-két TPCN có đầy đủ tên sản phẩm, tên/địa chỉ tổ chức công bố, tác dụng chính và khuyến cáo ''Thực phẩm này không phải là thuốc...'' (đọc rõ trên video).', 'Đảm bảo quảng cáo mỹ phẩm có tên mỹ phẩm, tính năng công dụng, tên/địa chỉ đơn vị chịu trách nhiệm đưa sản phẩm ra thị trường; phòng khám có số GPHĐ và địa chỉ.') },
    @{ Step = 'Đóng gói hồ sơ và xác định cơ quan tiếp nhận'; Actions = @('Hoàn thiện Đơn đề nghị xác nhận nội dung quảng cáo (Phụ lục 01 Thông tư 09/2015/TT-BYT) kèm 02 bản ma-két/kịch bản đóng dấu giáp lai.', 'Nộp hồ sơ tại Cục ATTP (với TPCN), Sở Y tế (với mỹ phẩm và dịch vụ khám chữa bệnh thuộc thẩm quyền Sở) hoặc Cục Quản lý Khám chữa bệnh (với bệnh viện thuộc Bộ).') },
    @{ Step = 'Theo dõi thẩm định và sửa đổi theo yêu cầu'; Actions = @('Theo dõi thời hạn xử lý (thông thường 10 ngày làm việc kể từ ngày nhận đủ hồ sơ hợp lệ) và tiếp nhận công văn yêu cầu chỉnh sửa nếu có.', 'Cắt gọt hoặc điều chỉnh lại ma-két/kịch bản đúng điểm góp ý của hội đồng thẩm định và nộp bổ sung.') },
    @{ Step = 'Lưu trữ Giấy xác nhận và kiểm soát triển khai thực tế'; Actions = @('Cấp mã Giấy xác nhận nội dung quảng cáo cho team Marketing/Agency; mọi ấn phẩm chạy thực tế phải khớp 100% nội dung đã được duyệt.', 'Thiết lập quy trình kiểm duyệt nội bộ trước khi đăng bài KOL/KOC để tránh lỗi quảng cáo thổi phồng công dụng ngoài phạm vi giấy phép.') }
)
$Rules = @(
    'Nguyên tắc đồng nhất 100%: Không được quảng cáo bất kỳ công dụng nào nằm ngoài nội dung đã ghi trên Phiếu công bố / Giấy phép hoạt động đã cấp.',
    'Quy tắc âm thanh video TPCN: Câu khuyến cáo ''Thực phẩm này không phải là thuốc và không có tác dụng thay thế thuốc chữa bệnh'' phải được đọc rõ ràng và hiển thị trên màn hình.',
    'Cấm sử dụng hình ảnh, trang phục, tên, thư tín của các đơn vị, cơ sở y tế, bác sĩ, dược sĩ để quảng cáo thực phẩm bảo vệ sức khỏe (Điều 27 Nghị định 15/2018/NĐ-CP).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Xin Giấy xác nhận nội dung quảng cáo mỹ phẩm, TPCN và dịch vụ khám chữa bệnh'
            Category = 'Y tế, Dược, Mỹ phẩm, TPCN & Giáo dục'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
