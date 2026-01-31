<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class CarteGrise extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'vehicule_id',
        'numero_serie',
        'proprietaire',
        'adresse',
        'puissance_fiscale',
        'date_emission',
        'date_expiration',
    ];

    protected $casts = [
        'date_emission' => 'date',
        'date_expiration' => 'date',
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

