<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Course;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Validator;

class CourseController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $courses = Course::all();
        return view('admin.courses.index', compact('courses'));
    }

    /**
     * Show the form for creating a new resource.
     */
    public function create()
    {
        return view('admin.courses.createOrEdit');
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        try {

            $validator =  Validator::make($request->all(), [
                'title' => 'required|string|max:255',
                'instructor' => 'required|string|max:255',
                'courseHead' => 'required|string|max:255',
            ]);

            Log::info(json_encode($validator->validated()));
            $course = Course::create($validator->validated());
            return redirect(route('admin.courses.index'))->with(['message'=> 'course created successfully']);
        } catch (\Throwable $th) {
            Log::error($th->getMessage());
            return back()->with(['message' => 'Something went wrong']);
        }
    }



    /**
     * Show the form for editing the specified resource.
     */
    public function edit(string $id)
    {
        $course = Course::find($id);
        return view('admin.courses.createOrEdit', ['course' => $course]);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        try {
           $validator =  Validator::make($request->all(), [
                'title' => 'required|string|max:255',
                'instructor' => 'required|string|max:255',
                'courseHead' => 'required|string|max:255',
            ]);

            $course = Course::where('id', $id)->update($validator->validated());
            return redirect(route('admin.courses.index'))->with(['message'=> 'course updated successfully']);
        } catch (\Throwable $th) {
            Log::error($th->getMessage());
            return back()->with(['message' => 'Something went wrong']);
        }
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $course = Course::find($id);
        if (!$course) {
            return back()->with(['message' => 'Course not found']);
        }
        $res = Course::find($id)->delete();
        if ($res) {
            return back()->with(['message' => 'Couse successfully deleted']);
        } else {
            return back()->with(['message' => 'Unable to delete course']);
        }
    }
}
