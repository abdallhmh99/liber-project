<?php

namespace App\Http\Controllers;

use App\Models\Category;
use Illuminate\Http\Request;

class CategoryController extends Controller
{
    public function store(Request $request)
    {
        $data = $request->validate([
            'name_ar' => 'required|string|max:255',
            'name_en' => 'required|string|max:255',
        ]);

        $category = Category::create([
            'name_ar' => trim($data['name_ar']),
            'name_en' => trim($data['name_en']),
        ]);

        return response()->json($category, 201);
    }
}