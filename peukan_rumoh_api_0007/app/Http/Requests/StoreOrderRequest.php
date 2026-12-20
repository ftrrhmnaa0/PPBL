<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class StoreOrderRequest extends FormRequest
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
        'product_id' => ['required', 'exists:products,id'],
        'jumlah' => ['required', 'integer', 'min:1'],
        'status' => [
            'required',
            'in:Menunggu,Diproses,Selesai,Dibatalkan'
        ],
    ];
}
}
