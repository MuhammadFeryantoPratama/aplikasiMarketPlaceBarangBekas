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
        'user_id',
        'category_id',
        'title',
        'description',
        'price',
        'condition',
        'location',
        'brand',
        'model',
        'barcode',
        'image_url',
        'tags',
        'flags',
        'is_recommended',
        'is_latest',
        'status',
    ];
}
