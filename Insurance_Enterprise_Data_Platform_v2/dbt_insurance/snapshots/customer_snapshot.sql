{% snapshot customer_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='customer_id',
        strategy='check',
        check_cols=[
            'city',
            'state',
            'email',
            'phone'
        ]
    )
}}

SELECT *
FROM
(
    SELECT *,
           ROW_NUMBER() OVER
           (
               PARTITION BY CUSTOMER_ID
               ORDER BY LOADED_AT DESC
           ) RN
    FROM {{ source('silver', 'dim_customers') }}
)
WHERE RN = 1

{% endsnapshot %}