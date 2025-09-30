<?php

namespace App\Http\Controllers;

use App\Models\HoraTrabajada;
use App\Models\Alumno;
use Illuminate\Http\Request;

class HoraTrabajadaController extends Controller
{
    // Obtener todas las horas trabajadas
    public function index()
    {
        $horas = HoraTrabajada::with('alumno')->get();
        return response()->json($horas);
    }

    // Registrar nuevas horas trabajadas
    public function store(Request $request, $alumnoId)
    {
        $validated = $request->validate([
            'plan_trabajo_id' => 'required|exists:plan_trabajo,id',
            'fecha' => 'required|date|before_or_equal:today',
            'horas' => 'required|integer|min:1|max:12',
            'descripcion' => 'nullable|string'
        ]);
    
        // Verificar duplicado
        if (HoraTrabajada::where('alumno_id', $alumnoId)  
            ->whereDate('fecha', $request->fecha)
            ->exists()
        ) {
            return response()->json([
                'message' => 'Ya existe un registro para este alumno en la fecha especificada'
            ], 409);
        }
    
        try {
            $alumno = Alumno::with('planesTrabajo')->findOrFail($alumnoId);
    
            // Verificar si el plan pertenece al alumno
            $plan = $alumno->planesTrabajo()->where('plan_trabajo_id', $validated['plan_trabajo_id'])->first();
    
            if (!$plan) {
                return response()->json(['message' => 'El plan de trabajo no está asignado al alumno.'], 400);
            }
    
            // Registrar las horas
            $registro = HoraTrabajada::create([
                'alumno_id' => $alumnoId,
                'plan_trabajo_id' => $validated['plan_trabajo_id'],
                'fecha' => $validated['fecha'],
                'horas' => $validated['horas']
            ]);
    
            // Actualizar horas en la tabla pivote
            $alumno->planesTrabajo()->updateExistingPivot($validated['plan_trabajo_id'], [
                'horas_completadas' => $plan->pivot->horas_completadas + $validated['horas']
            ]);
    
            return response()->json([
                'message' => 'Horas registradas exitosamente',
                'data' => $registro
            ], 201);
    
        } catch (\Exception $e) {
            return response()->json([
                'message' => 'Error al registrar horas',
                'error' => $e->getMessage()
            ], 500);
        }
    }
    

    // Obtener horas de un alumno específico
    public function show($id)
    {
        $hora = HoraTrabajada::with('alumno')->findOrFail($id);
        return response()->json($hora);
    }

    // Actualizar horas trabajadas
    public function update(Request $request, $id)
    {
        $hora = HoraTrabajada::findOrFail($id);

        $request->validate([
            'fecha' => 'date',
            'horas' => 'integer|min:1'
        ]);

        $hora->update($request->all());
        return response()->json($hora);
    }

    // Eliminar registro de horas
    public function destroy($id)
    {
        $hora = HoraTrabajada::findOrFail($id);
        $hora->delete();
        return response()->json(null, 204);
    }

    // Obtener horas de un alumno específico
    public function porAlumno($alumnoId)
    {
        try {
            $horas = HoraTrabajada::with(['planTrabajo:id,nombre'])
                ->where('alumno_id', $alumnoId)
                ->orderBy('fecha', 'desc')
                ->get();

            return response()->json([
                'success' => true,
                'data' => $horas->map(function ($hora) {
                    return [
                        'id' => $hora->id,
                        'fecha' => $hora->fecha,
                        'horas' => $hora->horas,
                        'plan_trabajo' => $hora->planTrabajo ? [
                            'id' => $hora->planTrabajo->id,
                            'nombre' => $hora->planTrabajo->nombre
                        ] : null,
                        'descripcion' => $hora->descripcion
                    ];
                })
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al obtener las horas trabajadas: ' . $e->getMessage()
            ], 500);
        }
    }

    // Obtener total de horas por alumno (nuevo endpoint)
    public function totalPorAlumno($alumnoId)
    {
        $total = HoraTrabajada::where('alumno_id', $alumnoId)
            ->sum('horas');

        return response()->json([
            'alumno_id' => $alumnoId,
            'total_horas' => $total
        ]);
    }

    // Obtener horas por rango de fechas (nuevo endpoint)
    public function porRangoFechas(Request $request)
    {
        $request->validate([
            'fecha_inicio' => 'required|date',
            'fecha_fin' => 'required|date|after_or_equal:fecha_inicio'
        ]);

        $horas = HoraTrabajada::with('alumno')
            ->whereBetween('fecha', [
                $request->fecha_inicio,
                $request->fecha_fin
            ])
            ->get();

        return response()->json($horas);
    }
}
