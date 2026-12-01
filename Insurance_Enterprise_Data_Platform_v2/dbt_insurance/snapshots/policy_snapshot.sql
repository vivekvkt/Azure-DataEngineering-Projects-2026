{% snapshot policy_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='policy_id',
        strategy='check',
        check_cols=[
            'status',
            'premium_amount'
        ]
    )
}}

SELECT *
FROM
(
    SELECT *,
           ROW_NUMBER() OVER
           (
               PARTITION BY POLICY_ID
               ORDER BY LOADED_AT DESC
           ) RN
    FROM {{ source('silver', 'dim_policies') }}
)
WHERE RN = 1

{% endsnapshot %}