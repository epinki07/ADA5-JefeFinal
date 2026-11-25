-- Apply after seed-postgres.sql to use ADA5's public Supabase Storage photos.
\set catalog_image_base 'https://zjolbagbvexaqsmaityn.supabase.co/storage/v1/object/public/productos'
\ir catalog-images-postgres.sql
