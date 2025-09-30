<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use App\Models\Departamento;

class Area extends Model
{
    use HasFactory;

    protected $fillable = [
        'nombre',
        'departamento_id'
    ];

    // Relación con departamento
    public function departamento(): BelongsTo
    {
        return $this->belongsTo(Departamento::class);
    }

    // Relación con alumnos
    public function alumnos(): HasMany
    {
        return $this->hasMany(Alumno::class);
    }
}