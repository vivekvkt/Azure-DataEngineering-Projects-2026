{% snapshot claim_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='claim_id',
        strategy='check',
        check_cols=[
            'claim_status',
            'approved_amount',
            'is_fraudulent',
            'processing_time_days'
        ]
    )
}}

SELECT *
FROM
(
    SELECT *,
           ROW_NUMBER() OVER
           (
               PARTITION BY claim_id
               ORDER BY loaded_at DESC
           ) rn
    FROM {{ source('silver', 'fct_claims') }}
)
WHERE rn = 1

{% endsnapshot %}