-- Supabase Migration: Create Users Table

-- Create users table
CREATE TABLE IF NOT EXISTS users (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  name TEXT,
  picture TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Enable Row Level Security on users table
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for users table
CREATE POLICY "Users can read their own record" 
ON users FOR SELECT 
TO authenticated 
USING (id = auth.uid());

CREATE POLICY "Users can insert their own record" 
ON users FOR INSERT 
TO authenticated 
WITH CHECK (id = auth.uid());

CREATE POLICY "Users can update their own record" 
ON users FOR UPDATE 
TO authenticated 
USING (id = auth.uid());