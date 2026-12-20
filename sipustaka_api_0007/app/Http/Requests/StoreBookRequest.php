<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class StoreBookRequest extends FormRequest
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
        'judul' => ['required', 'string', 'max:200'],
        'penulis' => ['required', 'string'],
        'penerbit' => ['required', 'string'],
        'tahun_terbit' => ['required', 'integer'],
        'stok' => ['required', 'integer', 'min:0'],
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
