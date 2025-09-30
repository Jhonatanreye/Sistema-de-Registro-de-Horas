<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class HoraTrabajada extends Model
{
    use HasFactory;

    // Especifica el nombre exacto de la tabla
    protected $table = 'horas_trabajadas';

    protected $fillable = [
        'alumno_id',
        'fecha',
        'horas',
        'plan_trabajo_id',
        'descripcion'
    ];

    protected $casts = [
        'fecha' => 'date:Y-m-d'
    ];

    public function alumno(): BelongsTo
    {
        return $this->belongsTo(Alumno::class);
    }

    public function planTrabajo()
    {
        return $this->belongsTo(PlanTrabajo::class);
    }
}