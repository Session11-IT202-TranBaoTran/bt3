-- xóa thủ tục nếu đã tồn tại
drop procedure if exists tinh_chi_phi_xuat_vien;

-- đổi delimiter để viết khối lệnh logic
delimiter //

create procedure tinh_chi_phi_xuat_vien(
    in p_tong_chi_phi decimal(18,2),    -- nhận tổng chi phí từ thu ngân
    in p_dien_benh_nhan varchar(20),    -- nhận diện bệnh nhân (bhyt, vip, thuong)
    out p_so_tien_thu decimal(18,2),   -- trả về số tiền cuối cùng phải thu
    out p_thong_bao varchar(255)       -- trả về thông báo trạng thái
)
begin
    -- bước 1: kiểm tra tính hợp lệ của dữ liệu đầu vào
    if p_tong_chi_phi < 0 then
        -- nếu chi phí âm, gán số tiền thu bằng 0 và báo lỗi theo yêu cầu
        set p_so_tien_thu = 0;
        set p_thong_bao = 'lỗi: chi phí không hợp lệ';
    else
        -- bước 2: tính toán dựa trên diện bệnh nhân (không phân biệt chữ hoa/thường)
        if p_dien_benh_nhan = 'bhyt' then
            -- giảm 80%, chỉ thu 20%
            set p_so_tien_thu = p_tong_chi_phi * 0.2;
        elseif p_dien_benh_nhan = 'vip' then
            -- giảm 10%, thu 90%
            set p_so_tien_thu = p_tong_chi_phi * 0.9;
        elseif p_dien_benh_nhan = 'thuong' then
            -- thu đủ 100%
            set p_so_tien_thu = p_tong_chi_phi;
        else
            -- trường hợp nhập sai diện bệnh nhân
            set p_so_tien_thu = p_tong_chi_phi;
            set p_thong_bao = 'cảnh báo: diện bệnh nhân lạ, tính 100% chi phí';
        end if;

        -- bước 3: gán thông báo thành công nếu không có lỗi chi phí âm
        if p_thong_bao is null or p_thong_bao not like 'lỗi%' then
            set p_thong_bao = 'đã tính toán xong';
        end if;
    end if;
end //

delimiter ;