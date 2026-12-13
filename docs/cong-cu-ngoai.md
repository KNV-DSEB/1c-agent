# Công cụ ngoài: superpowers và skill sơ đồ

Repo **không** chép skill ngoài vào trong. Mỗi máy trong đội tự cài một lần ở cấp người dùng, gõ trong Claude Code.
Không dùng ECC: nó trùng việc với superpowers (lập kế hoạch, TDD, review, subagent) và làm nặng context.

## 1. superpowers (bắt buộc)

```
/plugin install superpowers@claude-plugins-official
```

Nếu marketplace chính thức chưa có, dùng marketplace của tác giả:

```
/plugin marketplace add obra/superpowers-marketplace
/plugin install superpowers@superpowers-marketplace
```

Sau khi cài, khởi động lại Claude Code rồi gõ `/plugin` để kiểm tra superpowers đang bật.

## 2. Diagram Design (nên có, cho sơ đồ trong thuyết minh)

```
/plugin marketplace add cathrynlavery/diagram-design
/plugin install diagram-design@diagram-design
```

Skill này vẽ sơ đồ thành HTML + SVG. Muốn chèn vào Word/PDF thì lưu SVG hoặc chụp PNG vào `report/screenshots/`.
Không cài cũng được: khi đó dùng Mermaid trong `docs/design/processes.md` như mặc định.

## 3. Ghép superpowers với quy trình của repo

| Giai đoạn / lệnh của repo | Skill superpowers dùng kèm | Ghi chú |
|---|---|---|
| `/chon-doanh-nghiep`, `/thiet-ke` | brainstorming | Hỏi đáp để chốt nghiệp vụ trước khi đụng XML. Kết quả ghi vào `docs/design/`. |
| Trước `/xay-dung` | writing-plans | Kế hoạch theo lát cắt dọc của `docs/quy-trinh-lam-viec.md`. |
| `/xay-dung` | subagent-driven-development | Giao việc cho 8 agent 1C trong `.claude/agents/`, không dùng agent chung chung. |
| Build hoặc `/kiem-tra` lỗi | systematic-debugging | Đọc `dist/logs/*.log` và `check_solution.py` trước khi sửa. |
| Trước khi báo xong | verification / code review | "Xong" nghĩa là `build-all.ps1` chạy hết và `check_solution.py` không còn lỗi. |

## 4. TDD trong 1C

1C không có trình chạy test trong repo này. Khi skill TDD của superpowers đòi "viết test trước", hiểu "test" là:

1. Đỏ: thêm điều kiện cần đạt (một dòng trong `docs/design/test-scenarios.md` hoặc một kiểm tra trong `check_solution.py`)
   và xác nhận nó đang báo thiếu.
2. Xanh: dựng đối tượng hoặc code, chạy `build-all.ps1` và `check_solution.py --counts ...` cho tới khi qua.
3. Không cài thêm khung test 1C (xUnitFor1C, Vanessa) nếu đội chưa đồng ý.

## 5. Thứ tự ưu tiên khi hướng dẫn mâu thuẫn

1. Đề thi (`docs/de-bai.md`) và `CLAUDE.md`.
2. Skill 1C của repo: `1c-metadata-xml`, `bsl-coding`, `1c-reports-dcs`.
3. Skill của superpowers và Diagram Design.

Nguồn: https://claude.com/plugins/superpowers, https://github.com/obra/superpowers, https://github.com/cathrynlavery/diagram-design
(lệnh cài lấy theo README của từng repo, kiểm tra lại nếu lệnh đổi).
