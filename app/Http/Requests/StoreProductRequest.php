<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class StoreProductRequest extends FormRequest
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
        'nama' => ['required', 'string', 'max:200'],
        'deskripsi' => ['nullable', 'string'],
        'harga' => ['required', 'integer', 'min:0'],
        'stok' => ['required', 'integer', 'min:0'],
        'gambar' => [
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
        'gambar.max' => 'Ukuran gambar maksimal 2 MB.',
        'gambar.mimes' => 'Gambar harus berformat jpg, jpeg, atau png.',
    ];
}
}
