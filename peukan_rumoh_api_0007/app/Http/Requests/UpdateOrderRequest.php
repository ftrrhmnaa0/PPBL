<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class UpdateOrderRequest extends FormRequest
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
        'product_id' => [
            'sometimes',
            'required',
            'exists:products,id'
        ],
        'jumlah' => ['sometimes', 'required', 'integer', 'min:1'],
        'status' => [
            'sometimes',
            'required',
            'in:Menunggu,Diproses,Selesai,Dibatalkan'
        ],
    ];
}
}
