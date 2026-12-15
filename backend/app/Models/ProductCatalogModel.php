<?php

namespace App\Models;

use CodeIgniter\Model;

class ProductCatalogModel extends Model
{
    protected $table            = 'product_catalog';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $useTimestamps    = true;

    protected $allowedFields = [
        'barcode',
        'brand',
        'name',
        'category_id',
        'specs',
        'created_by',
    ];
}
