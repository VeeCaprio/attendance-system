<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>Register - Sistem Absensi</title>
    
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:ital,wght@0,100..900;1,100..900&display=swap" rel="stylesheet">
    
    <!-- Tailwind CSS -->
    <script src="https://cdn.tailwindcss.com"></script>
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    
    <style>
        * {
            font-family: 'Inter', sans-serif;
        }
        
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        @keyframes shimmer {
            0% {
                background-position: -100% 0;
            }
            100% {
                background-position: 100% 0;
            }
        }
        
        .animate-fadeInUp {
            animation: fadeInUp 0.6s ease-out;
        }
        
        .glass-effect {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
        }
        
        .input-group {
            position: relative;
            margin-bottom: 1.5rem;
        }
        
        .input-group input {
            width: 100%;
            padding: 0.75rem 1rem 0.75rem 2.5rem;
            border: 1.5px solid #e2e8f0;
            border-radius: 0.75rem;
            font-size: 0.95rem;
            transition: all 0.3s ease;
            background: white;
        }
        
        .input-group input:focus {
            outline: none;
            border-color: #8b5cf6;
            box-shadow: 0 0 0 3px rgba(139, 92, 246, 0.1);
        }
        
        .input-group i {
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 1rem;
        }
        
        .btn-register {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            transition: all 0.3s ease;
        }
        
        .btn-register:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 25px -5px rgba(102, 126, 234, 0.4);
        }
        
        .btn-register:active {
            transform: translateY(0);
        }
        
        .password-strength {
            height: 4px;
            transition: all 0.3s ease;
            border-radius: 4px;
        }
    </style>
</head>
<body class="min-h-screen bg-gradient-to-br from-slate-900 via-purple-900 to-slate-900 flex items-center justify-center p-4">
    
    <!-- Background Pattern -->
    <div class="absolute inset-0 overflow-hidden">
        <div class="absolute -top-40 -right-40 w-80 h-80 bg-purple-500 rounded-full mix-blend-multiply filter blur-3xl opacity-20 animate-pulse"></div>
        <div class="absolute -bottom-40 -left-40 w-80 h-80 bg-pink-500 rounded-full mix-blend-multiply filter blur-3xl opacity-20 animate-pulse delay-1000"></div>
    </div>
    
    <!-- Main Container -->
    <div class="relative w-full max-w-md animate-fadeInUp">
        
        <!-- Logo/Brand -->
        <div class="text-center mb-8">
            <div class="inline-flex items-center justify-center w-20 h-20 bg-white/10 backdrop-blur-lg rounded-2xl shadow-lg mb-4">
                <i class="fas fa-user-plus text-4xl text-white"></i>
            </div>
            <h1 class="text-3xl font-bold text-white mb-2">Daftar Akun</h1>
            <p class="text-purple-200 text-sm">Bergabung dengan Sistem Absensi</p>
        </div>
        
        <!-- Register Card -->
        <div class="glass-effect rounded-2xl shadow-2xl p-8 border border-white/20">
            
            <!-- Title -->
            <div class="text-center mb-6">
                <h2 class="text-2xl font-semibold text-gray-800">Create Account</h2>
                <p class="text-gray-500 text-sm mt-1">Isi data diri Anda dengan lengkap</p>
            </div>
            
            <!-- Form Register -->
            <form method="POST" action="{{ route('register') }}">
                @csrf
                
                <!-- Name -->
                <div class="input-group">
                    <i class="fas fa-user"></i>
                    <input type="text" 
                           name="name" 
                           value="{{ old('name') }}" 
                           placeholder="Nama Lengkap"
                           required 
                           autofocus>
                </div>
                @error('name')
                    <p class="text-red-500 text-xs mt-1 mb-3">{{ $message }}</p>
                @enderror
                
                <!-- Email -->
                <div class="input-group">
                    <i class="fas fa-envelope"></i>
                    <input type="email" 
                           name="email" 
                           value="{{ old('email') }}" 
                           placeholder="Email Address"
                           required>
                </div>
                @error('email')
                    <p class="text-red-500 text-xs mt-1 mb-3">{{ $message }}</p>
                @enderror
                
                <!-- Password -->
                <div class="input-group">
                    <i class="fas fa-lock"></i>
                    <input type="password" 
                           name="password" 
                           id="password"
                           placeholder="Password"
                           required>
                </div>
                @error('password')
                    <p class="text-red-500 text-xs mt-1 mb-3">{{ $message }}</p>
                @enderror
                
                <!-- Password Strength Indicator -->
                <div class="password-strength bg-gray-200 rounded-full mb-4 overflow-hidden">
                    <div id="passwordStrength" class="h-full w-0 transition-all duration-300" style="width: 0%"></div>
                </div>
                
                <!-- Confirm Password -->
                <div class="input-group">
                    <i class="fas fa-check-circle"></i>
                    <input type="password" 
                           name="password_confirmation" 
                           id="password_confirmation"
                           placeholder="Konfirmasi Password"
                           required>
                </div>
                
                <!-- Register Button -->
                <button type="submit" 
                        class="btn-register w-full text-white font-semibold py-3 rounded-xl transition-all duration-300 flex items-center justify-center gap-2">
                    <i class="fas fa-user-plus"></i>
                    <span>Register</span>
                </button>
                
                <!-- Login Link -->
                <div class="mt-6 text-center">
                    <p class="text-gray-600 text-sm">
                        Sudah punya akun? 
                        <a href="{{ route('login') }}" 
                           class="text-purple-600 hover:text-purple-700 font-semibold transition">
                            Login di sini
                        </a>
                    </p>
                </div>
            </form>
            
            <!-- Divider -->
            <div class="relative my-6">
                <div class="absolute inset-0 flex items-center">
                    <div class="w-full border-t border-gray-200"></div>
                </div>
                <div class="relative flex justify-center text-sm">
                    <span class="px-2 bg-transparent text-gray-400">Atau</span>
                </div>
            </div>
            
            <!-- Info -->
            <div class="text-center">
                <p class="text-xs text-gray-400">
                    <i class="fas fa-shield-alt mr-1"></i>
                    Data Anda aman dan terlindungi
                </p>
            </div>
        </div>
        
        <!-- Footer -->
        <div class="text-center mt-6">
            <p class="text-xs text-purple-200">
                &copy; {{ date('Y') }} Sistem Absensi. All rights reserved.
            </p>
        </div>
    </div>
    
    <!-- Password Strength Script -->
    <script>
        const passwordInput = document.getElementById('password');
        const confirmInput = document.getElementById('password_confirmation');
        const strengthBar = document.getElementById('passwordStrength');
        
        function checkPasswordStrength(password) {
            let strength = 0;
            
            if (password.length >= 6) strength += 25;
            if (password.match(/[a-z]+/)) strength += 25;
            if (password.match(/[A-Z]+/)) strength += 25;
            if (password.match(/[0-9]+/)) strength += 25;
            if (password.match(/[$@#&!]+/)) strength += 25;
            
            if (strength <= 25) {
                strengthBar.style.backgroundColor = '#ef4444';
                strengthBar.style.width = '25%';
            } else if (strength <= 50) {
                strengthBar.style.backgroundColor = '#f59e0b';
                strengthBar.style.width = '50%';
            } else if (strength <= 75) {
                strengthBar.style.backgroundColor = '#3b82f6';
                strengthBar.style.width = '75%';
            } else {
                strengthBar.style.backgroundColor = '#10b981';
                strengthBar.style.width = '100%';
            }
            
            return strength;
        }
        
        passwordInput.addEventListener('input', function() {
            checkPasswordStrength(this.value);
        });
        
        confirmInput.addEventListener('input', function() {
            if (this.value !== passwordInput.value) {
                this.style.borderColor = '#ef4444';
            } else {
                this.style.borderColor = '#10b981';
            }
        });
    </script>
    
</body>
</html>