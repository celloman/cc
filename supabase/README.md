# Supabase Database Setup

This directory contains the database schema and migration files for your application.

## Directory Structure

```
supabase/
├── migrations/
│   ├── 000001_create_users_table.sql
│   ├── 000002_create_user_data_table.sql
│   ├── 000003_create_user_sessions_table.sql
│   └── 000004_add_updated_at_triggers.sql
├── seed.sql
└── README.md
```

## Migrations

### 000001_create_users_table.sql
Creates the `users` table with:
- UUID primary key
- Email (unique)
- Name and picture fields
- Created and updated timestamps
- Row Level Security policies

### 000002_create_user_data_table.sql
Creates the `user_data` table for storing application-specific user data:
- References users table
- JSONB field for flexible data storage
- Title field
- Created and updated timestamps
- Row Level Security policies

### 000003_create_user_sessions_table.sql
Creates the `user_sessions` table for managing authentication sessions:
- References users table
- Session token with expiration
- Created timestamp
- Row Level Security policies

### 000004_add_updated_at_triggers.sql
Adds triggers to automatically update `updated_at` timestamps:
- Trigger on `users` table
- Trigger on `user_data` table

## Usage

1. **Apply Migrations**: 
   ```bash
   supabase db push --remote <your-connection-string>
   ```

2. **Using GitHub Integration**:
   When you push these files to your GitHub repository, Supabase will automatically apply the migrations.

3. **Seeding Data**:
   Modify `seed.sql` to add initial data if needed.

## Security

All tables have Row Level Security enabled with proper policies:
- Users can only access their own records
- Data is protected through Supabase's authentication system
- The anon key is safe to use in frontend code when RLS is properly configured

## Configuration

Make sure to configure the following in your Supabase project:
1. Enable Google OAuth in Authentication Providers
2. Set up proper redirect URLs
3. Configure URL settings for your domain(s)