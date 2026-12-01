{% snapshot agent_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='agent_id',
        strategy='check',
        check_cols=[
            'agent_name',
            'email',
            'phone',
            'region',
            'commission_rate'
        ]
    )
}}

SELECT *
FROM
(
    SELECT *,
           ROW_NUMBER() OVER
           (
               PARTITION BY agent_id
               ORDER BY loaded_at DESC
           ) rn
    FROM {{ source('silver', 'dim_agents') }}
)
WHERE rn = 1

{% endsnapshot %}