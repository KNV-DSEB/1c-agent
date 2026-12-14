# Quy trình nghiệp vụ (→ PDF mục 4.3)

Mỗi quy trình gồm bảng 6 cột, sơ đồ vẽ từ bảng, và điều kiện kiểm soát. Quy trình là **giả định sát thực tế** của đội,
không phải quy trình nội bộ đã được công ty xác nhận. Doanh nghiệp và vai trò: xem `business-spec.md`.

## Tên đối tượng 1C dùng trong các bảng

| Loại | Tên | Ý nghĩa |
|---|---|---|
| Catalog | `Items` | Hàng hóa và dịch vụ: máy lọc (có bảng con cấu hình lõi + chu kỳ thay theo tháng), lõi lọc, vật tư, dịch vụ |
| Catalog | `Units`, `Customers`, `CustomerSegments`, `ServiceAreas`, `Suppliers`, `Employees`, `Departments` | Đơn vị tính, khách hàng, nhóm khách, khu vực phục vụ, nhà cung cấp, nhân viên, bộ phận |
| Catalog | `InstalledEquipment` | Thiết bị đã lắp tại khách (chủ sở hữu: khách hàng; model, serial, địa chỉ lắp, ngày nghiệm thu), mỗi máy một thẻ |
| Document | `Quotation` | Báo giá (không ghi sổ) |
| Document | `SalesOrder` | Đơn hàng: số hợp đồng B2B, số ngày được nợ, ngày hẹn lắp (không ghi sổ) |
| Document | `GoodsIssue` | Phiếu xuất kho bán hàng |
| Document | `InstallationAcceptance` | Biên bản lắp đặt – nghiệm thu |
| Document | `MaintenanceOrder` | Phiếu bảo trì – thay lõi |
| Document | `CashReceipt` | Phiếu thu (tiền mặt / chuyển khoản) |
| Document | `GoodsReceipt` | Phiếu nhập hàng từ nhà cung cấp |
| Information register | `ItemPrices` | Giá bán theo ngày hiệu lực (periodic theo ngày, độc lập) |
| Information register | `FilterReplacements` | Mốc thay lõi theo thiết bị × lõi: ngày thay, hạn kế tiếp (periodic theo vị trí recorder; recorder là `InstallationAcceptance`, `MaintenanceOrder`) |
| Accumulation register | `Stock` | Tồn kho số lượng (số dư), một kho |
| Accumulation register | `CustomerSettlements` | Công nợ khách hàng theo khách × chứng từ phát sinh nợ (số dư) |
| Accumulation register | `Sales` | Doanh thu theo mảng, khách, mặt hàng (doanh số) |
| Role | `Sales`, `Technician`, `TechLead`, `Warehouse`, `Accountant`, `Director`, `ApproveQuotations`, `FullRights`, `SystemAdministrator`, `InteractiveOpenExtReportsAndDataProcessors` | Kinh doanh, Kỹ thuật viên, Trưởng kỹ thuật, Kho, Kế toán, Giám đốc, Duyệt báo giá, Toàn quyền, Quản trị hệ thống, Mở báo cáo/xử lý ngoài |

Quy ước cột "Ghi sổ": `(+)` tăng, `(−)` giảm với Accumulation register; "ghi bản ghi" với Information register;
"—" là không ghi sổ.

---

## QT1: Thiết lập danh mục và bảng giá bán

| STT | Ai | Hoạt động | Chứng từ / đối tượng 1C | Ghi sổ | Vai trò 1C |
|---|---|---|---|---|---|
| 1 | Thủ kho | Khi có model hoặc loại lõi mới: tạo mã hàng; với model máy, khai báo cấu hình lõi (lõi nào, chu kỳ thay bao nhiêu tháng) theo tài liệu nhà sản xuất | Catalog `Items` (bảng con `FilterConfig`) | — | `Warehouse` |
| 2 | Giám đốc | Tạo hoặc sửa dịch vụ (lắp đặt, thay lõi, vệ sinh…) | Catalog `Items` (loại Dịch vụ) | — | `Director` |
| 3 | Giám đốc | Ban hành giá bán mới khi nhà cung cấp đổi giá hoặc có khuyến mãi: thêm bản ghi giá với ngày hiệu lực mới, không sửa bản ghi cũ | IR `ItemPrices` | Ghi bản ghi (Kỳ = ngày hiệu lực, Mặt hàng, Giá) | `Director` |
| 4 | Giám đốc | Chỉnh ngưỡng chiết khấu cần duyệt, số ngày cảnh báo thay lõi | Constant `DiscountApprovalThreshold`, `DueWarningDays` | — | `Director` |
| 5 | Nhân viên kinh doanh | Tạo khách hàng mới: cá nhân/tổ chức, nhóm khách, khu vực, địa chỉ, số ngày được nợ (B2C 0, B2B theo hợp đồng), nhân viên phụ trách | Catalog `Customers` | — | `Sales` |
| 6 | Nhân viên kinh doanh | Tra giá hiện hành khi tư vấn khách (bảng giá trong phân hệ Kinh doanh, chỉ đọc) | IR `ItemPrices` (đọc) | — | `Sales` |

```mermaid
flowchart LR
  subgraph KHO["Kho (Warehouse)"]
    A1["1. Tạo mã hàng,<br/>cấu hình lõi + chu kỳ<br/>Catalog Items"]
  end
  subgraph GD["Giám đốc (Director)"]
    B2["2. Tạo dịch vụ<br/>Catalog Items"]
    B3["3. Ban hành giá<br/>theo ngày hiệu lực"]
    B4["4. Chỉnh ngưỡng chiết khấu,<br/>số ngày cảnh báo<br/>Constants"]
  end
  subgraph KD["Kinh doanh (Sales)"]
    C5["5. Tạo khách hàng<br/>Catalog Customers"]
    C6["6. Tra giá hiện hành"]
  end
  R[("IR ItemPrices")]
  A1 --> B3
  B2 --> B3
  B3 -->|ghi bản ghi| R
  R --> C6
  C5 --> C6
```

**Điều kiện kiểm soát:**

- Giá phải lớn hơn 0 (kiểm tra điền bắt buộc của tài nguyên `Price`). Chỉ `Director` (và `FullRights`) được sửa
  `ItemPrices` và Constant; các vai trò khác chỉ đọc.
- Đổi giá bằng bản ghi mới có ngày hiệu lực mới, nên lịch sử giá được giữ và báo giá cũ vẫn đúng giá tại ngày lập.
- Model máy (loại Máy lọc) phải có cấu hình lõi: ít nhất 1 lõi, chu kỳ > 0 tháng (chặn khi ghi mã hàng).

## QT2: Nhập hàng từ nhà cung cấp

| STT | Ai | Hoạt động | Chứng từ / đối tượng 1C | Ghi sổ | Vai trò 1C |
|---|---|---|---|---|---|
| 1 | Thủ kho | Đầu tuần xem tồn kho và số lõi sẽ đến hạn thay trong 30 ngày tới, lập danh sách đề xuất nhập | Báo cáo R2 (`Stock`, `FilterReplacements`) | — | `Warehouse` |
| 2 | Giám đốc | Duyệt đề xuất, đặt hàng với nhà cung cấp (ngoài hệ thống) | — | — | — |
| 3 | Thủ kho | Hàng về: kiểm đếm theo hóa đơn nhà cung cấp, lập và ghi sổ Phiếu nhập hàng (nhà cung cấp, số hóa đơn, mặt hàng, số lượng, đơn giá nhập) | Document `GoodsReceipt` | `Stock` (+) số lượng | `Warehouse` |
| 4 | Kế toán công nợ | Đối chiếu phiếu nhập với hóa đơn nhà cung cấp (chỉ xem) | Document `GoodsReceipt` (đọc) | — | `Accountant` |

```mermaid
flowchart LR
  subgraph KHO["Kho (Warehouse)"]
    A1["1. Xem R2: tồn +<br/>nhu cầu lõi 30 ngày"]
    A3["3. Kiểm đếm, lập và ghi sổ<br/>GoodsReceipt"]
  end
  subgraph GD["Giám đốc"]
    B2["2. Duyệt đề xuất,<br/>đặt hàng NCC (ngoài hệ thống)"]
  end
  subgraph KT["Kế toán (Accountant)"]
    C4["4. Đối chiếu với<br/>hóa đơn NCC"]
  end
  S[("AR Stock")]
  A1 --> B2 --> A3
  A3 -->|"(+) số lượng"| S
  A3 --> C4
```

**Điều kiện kiểm soát:**

- Số lượng và đơn giá nhập lớn hơn 0; bắt buộc chọn nhà cung cấp.
- Dịch vụ không được nhập kho (dòng có loại Dịch vụ bị chặn).
- Không hủy ghi sổ được phiếu nhập nếu sau khi bỏ phiếu đó tồn kho của mặt hàng bị âm (hàng đã xuất).

## QT3: Bán hàng – lắp đặt (B2C và B2B)

| STT | Ai | Hoạt động | Chứng từ / đối tượng 1C | Ghi sổ | Vai trò 1C |
|---|---|---|---|---|---|
| 1 | Nhân viên kinh doanh | Tiếp nhận nhu cầu (B2B: khảo sát nguồn nước tại khách). Lập Báo giá: khách, thiết bị, vật tư, dịch vụ lắp đặt; giá tự lấy từ `ItemPrices` tại ngày báo giá, không sửa được; nhập % chiết khấu từng dòng | Document `Quotation` | — | `Sales` |
| 2 | Hệ thống / Giám đốc | Có dòng chiết khấu vượt ngưỡng: báo giá tự chuyển "Chờ duyệt"; Giám đốc chuyển "Đã duyệt" hoặc "Từ chối". Nhân viên sửa lại báo giá đã duyệt thì báo giá quay về "Chờ duyệt" | Document `Quotation` (`Status`) | — | `Director` + `ApproveQuotations` |
| 3 | Nhân viên kinh doanh | Khách đồng ý: tạo Đơn hàng dựa trên Báo giá. B2B ghi số hợp đồng, số ngày được nợ. Ghi ngày hẹn lắp | Document `SalesOrder` (dựa trên `Quotation`) | — | `Sales` |
| 4 | Thủ kho | Theo phân công của Trưởng kỹ thuật, tạo Phiếu xuất kho dựa trên Đơn hàng, soạn thiết bị và vật tư, giao kỹ thuật viên ký nhận | Document `GoodsIssue` (dựa trên `SalesOrder`) | `Stock` (−) số lượng | `Warehouse` |
| 5 | Kỹ thuật viên | Lắp đặt tại khách, chạy thử, đo TDS; khách ký biên bản giấy | — | — | — |
| 6 | Kỹ thuật viên | Lập Biên bản lắp đặt – nghiệm thu dựa trên Phiếu xuất kho: dòng hàng và dịch vụ lấy từ đơn hàng, mỗi máy một dòng; nhập số serial từng máy rồi bấm "Tạo thẻ thiết bị" (tạo thẻ cho mọi dòng máy chưa có thẻ) | Document `InstallationAcceptance` (dựa trên `GoodsIssue`); Catalog `InstalledEquipment` | — (chưa ghi sổ) | `Technician` |
| 7 | Trưởng kỹ thuật | Kiểm tra biên bản (serial, chữ ký khách), ghi sổ. Hạn thanh toán = ngày nghiệm thu + số ngày được nợ trên đơn hàng | Document `InstallationAcceptance` | `CustomerSettlements` (+) tiền hàng + lắp đặt; `Sales` (+) theo mảng Bán thiết bị / Lắp đặt; `FilterReplacements` ghi bản ghi cho mỗi lõi của mỗi thiết bị (Kỳ = ngày nghiệm thu, Hạn kế tiếp = ngày nghiệm thu + chu kỳ lõi) | `TechLead` |
| 8 | Kế toán công nợ | Xuất hóa đơn GTGT (ngoài hệ thống); khoản nợ xuất hiện trên báo cáo công nợ, chuyển sang QT5 | Báo cáo R3 | — | `Accountant` |

```mermaid
flowchart TB
  subgraph KD["Kinh doanh (Sales)"]
    A1["1. Lập Quotation<br/>giá tự lấy, nhập % CK"]
    A3["3. Tạo SalesOrder<br/>dựa trên báo giá"]
  end
  subgraph GD["Giám đốc (ApproveQuotations)"]
    B2{"2. CK vượt ngưỡng?<br/>Duyệt / Từ chối"}
  end
  subgraph KHO["Kho (Warehouse)"]
    C4["4. GoodsIssue<br/>dựa trên đơn hàng"]
  end
  subgraph KTV["Kỹ thuật viên (Technician)"]
    D5["5. Lắp đặt, chạy thử"]
    D6["6. InstallationAcceptance<br/>mỗi máy một dòng + serial<br/>Tạo thẻ thiết bị"]
  end
  subgraph TKT["Trưởng kỹ thuật (TechLead)"]
    E7["7. Kiểm tra, ghi sổ biên bản"]
  end
  subgraph KT["Kế toán"]
    F8["8. Theo dõi nợ trên R3 → QT5"]
  end
  ST[("AR Stock")]
  CS[("AR CustomerSettlements")]
  SA[("AR Sales")]
  FR[("IR FilterReplacements")]
  A1 --> B2
  B2 -->|"không vượt / Đã duyệt"| A3
  B2 -->|"Từ chối"| A1
  A3 --> C4
  C4 -->|"(−)"| ST
  C4 --> D5 --> D6 --> E7
  E7 -->|"(+) nợ"| CS
  E7 -->|"(+) doanh thu"| SA
  E7 -->|"mốc lõi đầu tiên"| FR
  E7 --> F8
```

**Điều kiện kiểm soát:**

- Giá trên báo giá do hệ thống tính lại mỗi lần ghi theo giá tại ngày báo giá; cột giá chỉ đọc.
- Báo giá có dòng chiết khấu vượt ngưỡng chưa ở trạng thái "Đã duyệt" thì không tạo được đơn hàng (kiểm tra cả khi
  tạo dựa trên và khi ghi đơn hàng). Chỉ người có vai trò `ApproveQuotations` (hoặc `FullRights`) được chuyển trạng
  thái duyệt/từ chối. Nhân viên không có quyền duyệt ghi lại báo giá thì trạng thái tính lại (Nháp hoặc Chờ duyệt).
- Phiếu xuất kho không ghi sổ được nếu số lượng xuất vượt tồn (báo mặt hàng và số thiếu).
- Mỗi đơn hàng chỉ có một phiếu xuất kho đã ghi sổ; mỗi phiếu xuất kho chỉ có một biên bản nghiệm thu đã ghi sổ.
- Biên bản nghiệm thu: mỗi dòng máy lọc có số lượng 1 và bắt buộc có thẻ thiết bị đã lắp; ngày nghiệm thu không trước
  ngày phiếu xuất kho.
- Kỹ thuật viên lập và sửa được biên bản nhưng không ghi sổ được; chỉ Trưởng kỹ thuật ghi sổ.
- Không hủy ghi sổ được biên bản đã có phiếu thu đã ghi sổ (hủy phiếu thu trước).

## QT4: Bảo trì – thay lõi định kỳ

| STT | Ai | Hoạt động | Chứng từ / đối tượng 1C | Ghi sổ | Vai trò 1C |
|---|---|---|---|---|---|
| 1 | Nhân viên kinh doanh – CSKH | Đầu tuần mở báo cáo thiết bị có lõi quá hạn hoặc đến hạn trong số ngày cảnh báo, lọc theo khu vực; gọi khách hẹn ngày | Báo cáo R1 (`FilterReplacements`, lát cắt cuối) | — | `Sales` |
| 2 | Trưởng kỹ thuật | Lập Phiếu bảo trì dựa trên thẻ thiết bị đã lắp: hệ thống tự điền khách, các lõi đến hạn, giá lõi theo `ItemPrices`; ghi ngày hẹn, phân công kỹ thuật viên; trạng thái "Kế hoạch" | Document `MaintenanceOrder` (dựa trên Catalog `InstalledEquipment`) | — (chưa ghi sổ) | `TechLead` |
| 3 | Thủ kho | Xem lịch bảo trì trong ngày, soạn lõi giao kỹ thuật viên | Báo cáo R6, Document `MaintenanceOrder` (đọc) | — | `Warehouse` |
| 4 | Kỹ thuật viên | Thay lõi, vệ sinh, đo TDS tại khách; khách ký; thu tiền mặt nếu là B2C. Về văn phòng cập nhật phiếu: lõi thực thay (xóa dòng khách từ chối), công thay, chỉ số TDS trước/sau | Document `MaintenanceOrder` | — | `Technician` |
| 5 | Trưởng kỹ thuật | Chuyển trạng thái "Hoàn thành" (ngày chứng từ tự đặt bằng ngày hẹn, sửa nếu làm ngày khác), ghi sổ | Document `MaintenanceOrder` | `Stock` (−) lõi, vật tư đã dùng; `CustomerSettlements` (+) tiền lõi + công; `Sales` (+) mảng Bảo trì; `FilterReplacements` ghi bản ghi cho mỗi lõi đã thay (Kỳ = ngày thực hiện, Hạn kế tiếp = ngày thực hiện + chu kỳ) | `TechLead` |
| 6 | Kỹ thuật viên | Lõi đã soạn nhưng không dùng (khách hoãn) trả lại kho trong ngày; không cần chứng từ vì phiếu chỉ trừ tồn lõi thực thay | — | — | — |
| 7 | Kế toán / thủ quỹ | Thu tiền theo QT5 | — | — | `Accountant` |

```mermaid
flowchart TB
  subgraph KD["Kinh doanh – CSKH (Sales)"]
    A1["1. Xem R1, gọi khách hẹn ngày"]
  end
  subgraph TKT["Trưởng kỹ thuật (TechLead)"]
    B2["2. MaintenanceOrder dựa trên thẻ thiết bị<br/>tự điền lõi đến hạn, trạng thái Kế hoạch"]
    B5["5. Hoàn thành + ghi sổ<br/>ngày = ngày thực hiện"]
  end
  subgraph KHO["Kho (Warehouse)"]
    C3["3. Xem R6, soạn lõi"]
  end
  subgraph KTV["Kỹ thuật viên (Technician)"]
    D4["4. Thay lõi, đo TDS,<br/>cập nhật lõi thực thay"]
    D6["6. Trả lõi không dùng về kho"]
  end
  subgraph KT["Kế toán"]
    E7["7. Thu tiền → QT5"]
  end
  FR[("IR FilterReplacements")]
  ST[("AR Stock")]
  CS[("AR CustomerSettlements")]
  SA[("AR Sales")]
  FR -->|"lát cắt cuối"| A1
  A1 --> B2 --> C3 --> D4 --> B5
  D4 --> D6
  B5 -->|"(−) lõi"| ST
  B5 -->|"(+) nợ"| CS
  B5 -->|"(+) Bảo trì"| SA
  B5 -->|"mốc lõi mới"| FR
  B5 --> E7
```

**Điều kiện kiểm soát:**

- Chỉ ghi sổ khi trạng thái "Hoàn thành". Phiếu "Kế hoạch" không ảnh hưởng tồn kho, công nợ, doanh thu, mốc thay lõi.
- Không ghi sổ được nếu lõi/vật tư dùng vượt tồn kho.
- Lõi trên phiếu phải thuộc cấu hình lõi của model thiết bị; ngày thực hiện không trước ngày nghiệm thu của thiết bị.
- Kỹ thuật viên cập nhật được phiếu nhưng không ghi sổ được; chỉ Trưởng kỹ thuật ghi sổ.
- Không hủy ghi sổ được phiếu đã có phiếu thu đã ghi sổ.

## QT5: Thu tiền và theo dõi công nợ

| STT | Ai | Hoạt động | Chứng từ / đối tượng 1C | Ghi sổ | Vai trò 1C |
|---|---|---|---|---|---|
| 1 | Kế toán công nợ | Hằng ngày mở báo cáo công nợ: số còn nợ theo khách và theo chứng từ, hạn thanh toán, số ngày quá hạn | Báo cáo R3 (`CustomerSettlements`) | — | `Accountant` |
| 2 | Kỹ thuật viên (B2C) | Cuối ngày nộp tiền mặt đã thu tại nhà khách cho thủ quỹ, kèm biên bản/phiếu bảo trì có chữ ký | — | — | — |
| 3 | Kế toán công nợ / thủ quỹ | Lập Phiếu thu dựa trên Biên bản nghiệm thu hoặc Phiếu bảo trì: tự điền khách, chứng từ công nợ, số còn nợ; chọn tiền mặt/chuyển khoản (B2B đối chiếu sao kê ngân hàng); cho phép thu một phần | Document `CashReceipt` (dựa trên `InstallationAcceptance` hoặc `MaintenanceOrder`) | `CustomerSettlements` (−) số tiền thu | `Accountant` |
| 4 | Kế toán công nợ | Cuối tuần gửi danh sách khoản quá hạn cho Kinh doanh đôn đốc; Kinh doanh xem báo cáo công nợ, lọc theo nhân viên phụ trách | Báo cáo R3 | — | `Accountant`, `Sales` (xem) |
| 5 | Giám đốc | Cuối tháng xem công nợ theo nhóm tuổi nợ và xếp hạng khách, doanh thu theo mảng; quyết định chính sách bán chịu | Báo cáo R5, R4 | — | `Director` |

```mermaid
flowchart LR
  subgraph KT["Kế toán (Accountant)"]
    A1["1. Xem R3 công nợ"]
    A3["3. CashReceipt dựa trên<br/>biên bản / phiếu bảo trì"]
    A4["4. Gửi danh sách quá hạn"]
  end
  subgraph KTV["Kỹ thuật viên"]
    B2["2. Nộp tiền mặt B2C"]
  end
  subgraph KD["Kinh doanh (Sales)"]
    C4["4. Xem R3 lọc theo<br/>NV phụ trách, đôn đốc"]
  end
  subgraph GD["Giám đốc (Director)"]
    D5["5. Xem R5, R4<br/>chính sách bán chịu"]
  end
  CS[("AR CustomerSettlements")]
  CS --> A1
  B2 --> A3
  A1 --> A3
  A3 -->|"(−) số thu"| CS
  A1 --> A4 --> C4
  CS --> D5
```

**Điều kiện kiểm soát:**

- Số tiền thu lớn hơn 0 và không vượt số còn nợ của chứng từ được chọn (chặn khi ghi sổ).
- Khách trên phiếu thu luôn lấy theo chứng từ công nợ, không sửa tay.
- Chỉ `Accountant` (và `FullRights`) lập, ghi sổ phiếu thu. `Sales` chỉ xem báo cáo công nợ.
- Hạn thanh toán lấy từ chứng từ phát sinh nợ; khoản quá hạn là khoản còn nợ có hạn thanh toán trước ngày báo cáo.
