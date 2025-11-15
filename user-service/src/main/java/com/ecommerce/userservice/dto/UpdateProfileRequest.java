package com.ecommerce.userservice.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UpdateProfileRequest {

    @Size(min = 3, max = 50, message = "ユーザー名は3文字以上50文字以内で入力してください")
    private String username;

    @Email(message = "有効なメールアドレスを入力してください")
    private String email;

    @Size(min = 2, max = 50, message = "名前は2文字以上50文字以内で入力してください")
    private String firstName;

    @Size(min = 2, max = 50, message = "名前は2文字以上50文字以内で入力してください")
    private String lastName;

    @Size(max = 20, message = "電話番号は20文字以内で入力してください")
    private String phoneNumber;
}
