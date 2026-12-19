<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ServiceRequest extends Model
{
    protected $fillable = [
        'ticket_code',
        'type',
        'full_name',
        'email',
        'phone',
        'institution',
        'subject',
        'description',
        'preferred_date',
        'status',
        'admin_notes',
    ];

    protected function casts(): array
    {
        return [
            'preferred_date' => 'date:Y-m-d',
        ];
    }
}
