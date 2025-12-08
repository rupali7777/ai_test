@extends('admin.layouts.app')

@section('content')
<div class="container">
    <div class="row justify-content-center">
        <div class="col-md-8">
            <div class="card">
                <div class="card-header">{{ __('Courses') }}</div>

                <div class="card-body">
                    @if (session('status'))
                    <div class="alert alert-success" role="alert">
                        {{ session('status') }}
                    </div>
                    @endif

                    {{ __('Press to create Courses!') }}

                    <a href="{{ route('admin.courses.create') }}" class="card-link">Create</a>

                    <table class="table">
                        <thead>
                            <tr>
                                <th scope="col">#</th>
                                <th scope="col">Title</th>
                                <th scope="col">Instructor</th>
                                <th scope="col">Course Head</th>
                                <th scope="col">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            @foreach ($courses as $index => $course)
                            <tr>
                                <th scope="row">{{$index + 1}}</th>
                                <td>{{$course->title}}</td>
                                <td>{{$course->instructor}}</td>
                                <td>{{$course->courseHead}}</td>
                                <td><a href="{{ route('admin.courses.edit', $course->id) }}"
                                        class="btn btn-primary d-inline-flex align-items-center gap-2 px-3 py-2 shadow-sm">
                                        <i class="bi bi-pencil-square"></i>
                                        Edit Course
                                    </a> <br>
                                    <form action="{{ route('admin.courses.destroy', $course->id) }}" method="post">
                                        @method('delete')
                                        @csrf
                                        <button class="btn btn-danger">Delete</button>
                                    </form>
                                </td>
                            </tr>
                            @endforeach


                        </tbody>
                    </table>


                </div>
            </div>
        </div>
    </div>
</div>
@endsection