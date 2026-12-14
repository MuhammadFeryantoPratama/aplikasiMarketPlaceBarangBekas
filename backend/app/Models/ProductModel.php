<?php

namespace App\Models;

use CodeIgniter\Model;

class ProductModel extends Model
{
    protected $table            = 'products';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $useTimestamps    = true;

    protected $allowedFields = [
        'category_id',
        'title',
        'description',
        'price',
        'condition',
        'location',
        'brand',
        'model',
        'image_url',
        'is_recommended',
        'is_latest',
        'status',
    ];
}
