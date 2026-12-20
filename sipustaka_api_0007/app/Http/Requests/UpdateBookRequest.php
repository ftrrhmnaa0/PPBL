<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class UpdateBookRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
   public function authorize(): bool
{
    return true;
}

public function rules(): array
{
    return [
        'judul' => ['sometimes', 'required', 'string', 'max:200'],
        'penulis' => ['sometimes', 'required', 'string'],
        'penerbit' => ['sometimes', 'required', 'string'],
        'tahun_terbit' => ['sometimes', 'required', 'integer'],
        'stok' => ['sometimes', 'required', 'integer', 'min:0'],
        'cover' => [
            'nullable',
            'file',
            'max:2048',
            'mimes:jpg,jpeg,png'
        ],
    ];
}

public function messages(): array
{
    return [
        'cover.max' => 'Ukuran sampul maksimal 2 MB.',
        'cover.mimes' => 'Sampul harus berformat jpg, jpeg, atau png.',
    ];
}
}
