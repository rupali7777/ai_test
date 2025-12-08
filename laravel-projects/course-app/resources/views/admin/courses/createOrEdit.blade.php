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

                   <form class="row g-3"
                    action="{{ isset($course) ? route('admin.courses.update', $course->id) : route('admin.courses.store') }}"
                    method="post">

                    
                    @if(isset($course))
                    @method('put')
                    @else
                    @method('post')
                    @endif
                        @csrf
                        <input type="hidden" name="id" value="{{ $course->id }}">
                        <div class="col-md-4">
                            <label for="validationServer01" class="form-label">Title</label>
                            <input type="text" class="form-control is-invalid" id="validationServer01" name="title" value="{{ $course?->title }}" required>
                            
                        </div>
                        <div class="col-md-4">
                            <label for="validationServer02" class="form-label">Instructor Name</label>
                            <input type="text" class="form-control is-invalid" id="validationServer02" name="instructor" value="{{ $course?->instructor }}" required>
                            
                        </div>

                        <div class="col-md-4">
                            <label for="validationServer02" class="form-label">Course Head</label>
                            <input type="text" class="form-control is-invalid" id="validationServer02" name="courseHead" value="{{ $course?->courseHead }}" required>
                           
                        </div>
                        
                      
                        <div class="col-12">
                            <button class="btn btn-primary" type="submit">{{ isset($course) ? 'Update Form': 'Submit Form' }}</button>
                        </div>
                    </form>


                </div>
            </div>
        </div>
    </div>
</div>
@endsection