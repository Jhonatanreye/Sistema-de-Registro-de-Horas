<?php

namespace App\Http\Controllers;

use App\Models\Area;
use App\Models\Departamento;
use App\Models\Alumno;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class AreaController extends Controller
{
    // Obtener todas las áreas
    public function index()
    {
        $areas = Area::with('departamento')->get();
        return response()->json($areas);
    }

    // Crear una nueva área
    // Crear una nueva área
    public function store(Request $request)
    {
        try {
            $validated = $request->validate([
                'nombre' => 'required|string|max:255',
                'departamento_id' => [
                    'required',
                    'integer',
                    Rule::exists('departamentos', 'id')
                ]
            ]);

            $area = Area::create($validated);
            return response()->json($area, 201);
        } catch (\Exception $e) {
            // Retornar error 500 en caso de fallo en el servidor
            return response()->json([
                'mensaje' => 'Error interno del servidor al crear el área',
                'error' => $e->getMessage(),
                'detalles' => 'Por favor contacte al administrador del sistema'
            ], 500);
        }
    }

    // Obtener un área específica
    public function show($id)
    {
        $area = Area::with(['departamento', 'alumnos'])->findOrFail($id);
        return response()->json($area);
    }

    // Actualizar un área
    public function update(Request $request, $id)
    {
        $area = Area::findOrFail($id);

        $request->validate([
            'nombre' => 'required|max:255',
            'departamento_id' => 'required|exists:departamentos,id'
        ]);

        $area->update($request->all());
        return response()->json($area);
    }

    // Eliminar un área
    public function destroy($id)
    {
        $area = Area::findOrFail($id);

        // Verificar si tiene alumnos asociados
        if ($area->alumnos()->exists()) {
            return response()->json([
                'message' => 'No se puede eliminar el área porque tiene alumnos asociados'
            ], 422);
        }

        $area->delete();
        return response()->json(null, 204);
    }

    // Obtener áreas por departamento (endpoint adicional)
    public function porDepartamento($departamentoId)
    {
        $departamento = Departamento::findOrFail($departamentoId);
        $areas = $departamento->areas;
        return response()->json($areas);
    }
    
    // Asignar un área a un alumno
    public function asignarAreaAAlumno(Request $request, $alumnoId)
    {
        try {
            // Validar que el alumno existe
            $alumno = Alumno::findOrFail($alumnoId);
            
            // Validar los datos de entrada
            $validated = $request->validate([
                'area_id' => [
                    'required',
                    'integer',
                    Rule::exists('areas', 'id')
                ]
            ]);
            
            // Actualizar el área del alumno
            $alumno->area_id = $validated['area_id'];
            $alumno->save();
            
            return response()->json([
                'mensaje' => 'Área asignada correctamente al alumno',
                'alumno' => $alumno->load('area')
            ], 200);
            
        } catch (\Illuminate\Database\Eloquent\ModelNotFoundException $e) {
            return response()->json([
                'mensaje' => 'No se encontró el alumno especificado',
                'error' => $e->getMessage()
            ], 404);
        } catch (\Exception $e) {
            return response()->json([
                'mensaje' => 'Error al asignar el área al alumno',
                'error' => $e->getMessage()
            ], 500);
        }
    }
}
