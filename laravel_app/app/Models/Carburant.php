<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Carburant extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'vehicule_id',
        'type_carburant',
        'quantite_litres',
        'prix_total',
        'date_recharge',
    ];

    protected $casts = [
        'quantite_litres' => 'decimal:2',
        'prix_total' => 'decimal:2',
        'date_recharge' => 'date',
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
