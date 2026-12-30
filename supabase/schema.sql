-- Smart Student Hub: PostgreSQL Schema, Role-Based RLS Policies & Storage Setup
-- Run this script in your Supabase Project -> SQL Editor.

create extension if not exists "pgcrypto";

-- 1. Academic Departments
create table if not exists public.departments (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  name text not null,
  hod_name text not null default 'Unassigned',
  created_at timestamptz not null default now()
);

-- 2. User Profiles (Source of Truth for Role Verification)
-- Never trust a client-side dropdown role; always read role from this table.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text unique not null,
  role text not null check (role in ('admin', 'principal', 'hod', 'tutor', 'student')),
  department_code text references public.departments(code) on update cascade,
  avatar_path text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- 3. Students Directory
create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete set null,
  register_no text unique not null,
  full_name text not null,
  email text unique not null,
  department_code text not null references public.departments(code) on update cascade,
  year_of_study int not null check (year_of_study between 1 and 4),
  section text not null check (section in ('A', 'B', 'C', 'D')),
  attendance_pct numeric(5,2) not null default 0.00,
  cgpa numeric(4,2) not null default 0.00,
  status text not null default 'Active',
  avatar_path text,
  created_at timestamptz not null default now()
);

-- 4. Faculty Directory
create table if not exists public.faculty (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete set null,
  employee_id text unique not null,
  full_name text not null,
  email text unique not null,
  department_code text not null references public.departments(code) on update cascade,
  designation text not null,
  phone text,
  courses_count int not null default 0,
  status text not null default 'Active',
  avatar_path text,
  created_at timestamptz not null default now()
);

-- 5. Attendance Monitoring Records
create table if not exists public.attendance_records (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete cascade,
  department_code text not null references public.departments(code) on update cascade,
  attendance_date date not null,
  year_of_study int not null check (year_of_study between 1 and 4),
  section text not null,
  classes_attended int not null default 0,
  total_classes int not null default 0,
  status text not null default 'Good',
  recorded_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

-- 6. Academic Performance Records
create table if not exists public.academic_records (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete cascade,
  semester int not null check (semester between 1 and 8),
  sgpa numeric(4,2) not null,
  cgpa numeric(4,2) not null,
  credits_earned int not null default 0,
  created_at timestamptz not null default now(),
  unique (student_id, semester)
);

-- 7. Certificates & Internships (backed by Supabase Storage)
create table if not exists public.certificates_internships (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete cascade,
  student_register_no text not null,
  student_name text not null,
  department_code text not null references public.departments(code) on update cascade,
  year_of_study int not null default 1,
  section text not null default 'A',
  title text not null,
  category text not null check (category in ('certificate', 'internship')),
  issuer text not null,
  status text not null default 'pending' check (status in ('pending', 'verified', 'rejected')),
  storage_bucket text not null default 'certificates',
  storage_path text not null,
  file_type text not null default 'PDF',
  remarks text,
  verified_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

-- 8. Admin Notifications
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  message text not null,
  category text not null default 'System',
  target_role text not null default 'admin',
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- Helper Functions for Row Level Security (RLS)
create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role
  from public.profiles
  where id = auth.uid()
    and is_active = true
  limit 1;
$$;

create or replace function public.current_user_department()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select department_code
  from public.profiles
  where id = auth.uid()
    and is_active = true
  limit 1;
$$;

-- Enable RLS across all tables
alter table public.departments enable row level security;
alter table public.profiles enable row level security;
alter table public.students enable row level security;
alter table public.faculty enable row level security;
alter table public.attendance_records enable row level security;
alter table public.academic_records enable row level security;
alter table public.certificates_internships enable row level security;
alter table public.notifications enable row level security;

-- Profiles Policies: users can read own profile; Admin has full control; Principal can read summaries
create policy "profiles_self_read" on public.profiles
  for select using (id = auth.uid() or public.current_user_role() in ('admin', 'principal'));

create policy "profiles_admin_write" on public.profiles
  for all using (public.current_user_role() = 'admin')
  with check (public.current_user_role() = 'admin');

-- Departments Policies: Admin full CRUD; Principal & staff read-only
create policy "departments_read" on public.departments
  for select using (public.current_user_role() in ('admin', 'principal', 'hod', 'tutor', 'student'));

create policy "departments_admin_write" on public.departments
  for all using (public.current_user_role() = 'admin')
  with check (public.current_user_role() = 'admin');

-- Students Policies:
-- Admin: full access
-- Principal: read-only college-wide
-- HOD/Tutor: read own department
-- Student: read own record only
create policy "students_select_rbac" on public.students
  for select using (
    public.current_user_role() in ('admin', 'principal')
    or (public.current_user_role() in ('hod', 'tutor') and department_code = public.current_user_department())
    or (public.current_user_role() = 'student' and user_id = auth.uid())
  );

create policy "students_admin_write" on public.students
  for all using (public.current_user_role() = 'admin')
  with check (public.current_user_role() = 'admin');

-- Faculty Policies: Admin full CRUD; Principal read-only; HOD read own department
create policy "faculty_select_rbac" on public.faculty
  for select using (
    public.current_user_role() in ('admin', 'principal')
    or (public.current_user_role() = 'hod' and department_code = public.current_user_department())
  );

create policy "faculty_admin_write" on public.faculty
  for all using (public.current_user_role() = 'admin')
  with check (public.current_user_role() = 'admin');

-- Attendance Policies: Admin full CRUD; Principal read-only; HOD/Tutor scoped
create policy "attendance_select_rbac" on public.attendance_records
  for select using (
    public.current_user_role() in ('admin', 'principal')
    or (public.current_user_role() in ('hod', 'tutor') and department_code = public.current_user_department())
  );

create policy "attendance_admin_tutor_write" on public.attendance_records
  for all using (public.current_user_role() in ('admin', 'tutor'))
  with check (public.current_user_role() in ('admin', 'tutor'));

-- Academic Records Policies: Admin full CRUD; Principal read-only
create policy "academic_select_rbac" on public.academic_records
  for select using (public.current_user_role() in ('admin', 'principal', 'hod', 'tutor'));

create policy "academic_admin_write" on public.academic_records
  for all using (public.current_user_role() = 'admin')
  with check (public.current_user_role() = 'admin');

-- Certificates & Internships Policies: Admin full CRUD; Principal read-only
create policy "certificates_select_rbac" on public.certificates_internships
  for select using (
    public.current_user_role() in ('admin', 'principal')
    or (public.current_user_role() in ('hod', 'tutor') and department_code = public.current_user_department())
  );

create policy "certificates_admin_write" on public.certificates_internships
  for all using (public.current_user_role() = 'admin')
  with check (public.current_user_role() = 'admin');

-- Notifications Policies
create policy "notifications_select_rbac" on public.notifications
  for select using (public.current_user_role() in ('admin', 'principal'));

create policy "notifications_admin_write" on public.notifications
  for all using (public.current_user_role() = 'admin')
  with check (public.current_user_role() = 'admin');

-- 9. Supabase Storage Buckets for Student Images & Certificate PDFs
insert into storage.buckets (id, name, public)
values ('student-avatars', 'student-avatars', false)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('certificates', 'certificates', false)
on conflict (id) do nothing;

-- Storage Object RLS Policies
create policy "storage_avatars_read" on storage.objects
  for select using (
    bucket_id = 'student-avatars'
    and auth.role() = 'authenticated'
  );

create policy "storage_avatars_admin_write" on storage.objects
  for all using (
    bucket_id = 'student-avatars'
    and public.current_user_role() = 'admin'
  )
  with check (
    bucket_id = 'student-avatars'
    and public.current_user_role() = 'admin'
  );

create policy "storage_certificates_read" on storage.objects
  for select using (
    bucket_id = 'certificates'
    and (
      public.current_user_role() in ('admin', 'principal', 'hod', 'tutor')
      or owner = auth.uid()
    )
  );

create policy "storage_certificates_upload" on storage.objects
  for insert with check (
    bucket_id = 'certificates'
    and auth.role() = 'authenticated'
  );

create policy "storage_certificates_admin_manage" on storage.objects
  for all using (
    bucket_id = 'certificates'
    and public.current_user_role() = 'admin'
  );
