<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Entretien extends Model
{
    use HasFactory;

    protected $fillable = [
        'vehicule_id',
        'type_entretien',
        'description',
        'cout',
        'statut',
        'date_entretien',
        'user_id',
    ];

    protected $casts = [
        'date_entretien' => 'date',
        'cout' => 'decimal:2',
    ];

    public function vehicule()
    {
        return $this->belongsTo(Voiture::class, 'vehicule_id');
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}

