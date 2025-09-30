<?php
namespace App\Http\Controllers;

use App\Models\PlanTrabajo;
use App\Models\Alumno;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class PlanTrabajoController extends Controller
{
    // Obtener todos los planes
    public function index()
    {
        $planes = PlanTrabajo::all();
        return response()->json($planes);
    }

    // Crear nuevo plan
    public function store(Request $request)
    {
        $request->validate([
            'nombre' => 'required|string|max:50',
            'horas_requeridas' => 'required|integer|min:1',
            'descripcion' => 'nullable|string'
        ]);

        $plan = PlanTrabajo::create($request->all());

        return response()->json([
            'message' => 'Plan creado exitosamente',
            'data' => $plan
        ], 201);
    }

    // Mostrar detalles de un plan
    public function show($id)
    {
        $plan = PlanTrabajo::findOrFail($id);
        return response()->json($plan);
    }

    // Actualizar un plan de trabajo
    public function update(Request $request, $id)
    {
        try {
            $request->validate([
                'nombre' => 'required|string|max:50',
                'horas_requeridas' => 'required|integer|min:1',
                'descripcion' => 'nullable|string'
            ]);

            $plan = PlanTrabajo::findOrFail($id);
            $plan->update($request->all());

            return response()->json([
                'success' => true,
                'message' => 'Plan actualizado exitosamente',
                'data' => $plan
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al actualizar el plan',
                'error' => $e->getMessage()
            ], 500);
        }
    }
    
    // Asignar un plan de trabajo a un alumno
    public function asignarAlumno(Request $request, $id)
    {
        $request->validate([
            'alumno_id' => 'required|exists:alumnos,id',
            'fecha_inicio' => 'required|date',
            'fecha_fin' => 'required|date|after_or_equal:fecha_inicio'
        ]);
        
        $plan = PlanTrabajo::findOrFail($id);
        $alumno = Alumno::findOrFail($request->alumno_id);
        
        // Log para verificar IDs
        Log::info('Asignando plan', ['alumno_id' => $alumno->id, 'plan_trabajo_id' => $id]);
        
        // Verificar si ya tiene asignado este plan
        if ($alumno->planesTrabajo()->where('plan_trabajo_id', $id)->exists()) {
            return response()->json([
                'message' => 'El alumno ya tiene asignado este plan de trabajo'
            ], 422);
        }
        
        // Asignar el plan al alumno
        $alumno->planesTrabajo()->attach($id, [
            'fecha_inicio' => $request->fecha_inicio,
            'fecha_fin' => $request->fecha_fin,
            'horas_completadas' => 0
        ]);
        
        return response()->json([
            'message' => 'Plan de trabajo asignado exitosamente al alumno',
            'data' => $alumno->load('planesTrabajo')
        ], 201);
    }

    // Obtener planes de trabajo de un alumno específico
    public function planesPorAlumno($alumno)
    {
        try {
            $alumno = Alumno::with('planesTrabajo')->findOrFail($alumno);
            
            return response()->json([
                'success' => true,
                'data' => $alumno->planesTrabajo
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al obtener los planes de trabajo del alumno',
                'error' => $e->getMessage()
            ], 404);
        }
    }

    // Actualizar fechas de un plan de trabajo asignado
    public function actualizarFechas(Request $request, $planId, $alumnoId)
    {
        try {
            $request->validate([
                'fecha_inicio' => 'required|date',
                'fecha_fin' => 'required|date|after_or_equal:fecha_inicio'
            ]);

            $plan = PlanTrabajo::findOrFail($planId);
            $alumno = Alumno::findOrFail($alumnoId);

            // Actualizar las fechas en la tabla pivot
            $alumno->planesTrabajo()->updateExistingPivot($planId, [
                'fecha_inicio' => $request->fecha_inicio,
                'fecha_fin' => $request->fecha_fin
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Fechas actualizadas exitosamente',
                'data' => $alumno->planesTrabajo()->where('plan_trabajo_id', $planId)->first()
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al actualizar las fechas',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    // Eliminar un plan de trabajo
    public function destroy($id)
    {
        try {
            $plan = PlanTrabajo::findOrFail($id);
            
            // Eliminar las asignaciones de alumnos a este plan
            $plan->alumnos()->detach();
            
            // Eliminar el plan
            $plan->delete();
            
            return response()->json([
                'success' => true,
                'message' => 'Plan de trabajo eliminado exitosamente'
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al eliminar el plan de trabajo',
                'error' => $e->getMessage()
            ], 500);
        }
    }
}