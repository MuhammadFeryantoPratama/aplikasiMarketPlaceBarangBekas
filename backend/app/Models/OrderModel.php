<?php

namespace App\Models;

use CodeIgniter\Model;

class OrderModel extends Model
{
    protected $table            = 'orders';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $useTimestamps    = true;

    protected $allowedFields = [
        'buyer_id',
        'seller_id',
        'product_id',
        'price',
        'delivery_method',
        'status',
        'handover_token',
        'handover_confirmed_at',
    ];
}
