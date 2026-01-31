<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Transaction extends Model
{
    use HasFactory;

    protected $fillable = [
        'montant',
        'description',
        'categorie',
        'type_transaction',
        'date_transaction',
        'user_id',
        'vehicule_id',
    ];

    protected $casts = [
        'date_transaction' => 'date',
        'montant' => 'decimal:2',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function vehicule()
    {
        return $this->belongsTo(Voiture::class, 'vehicule_id');
    }
}

