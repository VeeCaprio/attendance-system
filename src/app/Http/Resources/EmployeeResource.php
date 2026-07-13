<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class EmployeeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'division' => $this->division?->name,
            'shift' => $this->shift?->name,
            'phone' => $this->phone,
            'is_active' => $this->is_active,
        ];
    }
}