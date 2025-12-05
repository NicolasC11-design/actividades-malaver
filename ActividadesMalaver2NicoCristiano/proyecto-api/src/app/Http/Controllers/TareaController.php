<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Tarea;
use Illuminate\Support\Facades\Auth;

class TareaController extends Controller
{
    public function index()
    {
        // Todas las tareas del usuario autenticado
        return Tarea::where('user_id', Auth::id())->get();
    }

    public function store(Request $request)
    {
        $request->validate([
            'titulo' => 'required|string',
            'descripcion' => 'nullable|string',
        ]);

        $tarea = Tarea::create([
            'user_id' => Auth::id(),
            'titulo' => $request->titulo,
            'descripcion' => $request->descripcion,
        ]);

        return response()->json($tarea, 201);
    }

    public function show($id)
    {
        $tarea = Tarea::where('user_id', Auth::id())->find($id);

        if (! $tarea) {
            return response()->json(['error' => 'Tarea no encontrada'], 404);
        }

        return $tarea;
    }

    public function update(Request $request, $id)
    {
        $tarea = Tarea::where('user_id', Auth::id())->find($id);

        if (! $tarea) {
            return response()->json(['error' => 'Tarea no encontrada'], 404);
        }

        $tarea->update($request->all());

        return $tarea;
    }

    public function destroy($id)
    {
        $tarea = Tarea::where('user_id', Auth::id())->find($id);

        if (! $tarea) {
            return response()->json(['error' => 'Tarea no encontrada'], 404);
        }

        $tarea->delete();

        return response()->json(['message' => 'Tarea eliminada']);
    }
}
