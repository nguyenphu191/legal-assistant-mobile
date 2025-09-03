// lib/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../providers/auth_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/loading_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _rememberMe = false;
  
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                
                // Logo and title
                _buildHeader(),
                
                const SizedBox(height: 48),
                
                // Login form
                _buildLoginForm(),
                
                const SizedBox(height: 24),
                
                // Login button
                _buildLoginButton(),
                
                const SizedBox(height: 16),
                
                // Forgot password
                _buildForgotPassword(),
                
                const SizedBox(height: 32),
                
                // Divider
                _buildDivider(),
                
                const SizedBox(height: 32),
                
                // Social login buttons
                _buildSocialButtons(),
                
                const SizedBox(height: 32),
                
                // Register link
                _buildRegisterLink(),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildHeader() {
    return Column(
      children: [
        // Logo
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppColors.primaryGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.gavel,
            size: 40,
            color: Colors.white,
          ),
        ),
        
        const SizedBox(height: 24),
        
        Text(
          'Chào mừng trở lại!',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onBackground,
          ),
        ),
        
        const SizedBox(height: 8),
        
        Text(
          'Đăng nhập để tiếp tục sử dụng AI Trợ lý Pháp luật',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
  
  Widget _buildLoginForm() {
    return Column(
      children: [
        // Email field
        CustomTextField(
          controller: _emailController,
          label: 'Email',
          hint: 'Nhập địa chỉ email',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          prefixIcon: Icons.email_outlined,
          validator: _validateEmail,
        ),
        
        const SizedBox(height: 16),
        
        // Password field
        CustomTextField(
          controller: _passwordController,
          label: 'Mật khẩu',
          hint: 'Nhập mật khẩu',
          obscureText: !_isPasswordVisible,
          textInputAction: TextInputAction.done,
          prefixIcon: Icons.lock_outlined,
          suffixIcon: IconButton(
            icon: Icon(
              _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
              color: AppColors.onSurfaceVariant,
            ),
            onPressed: () {
              setState(() {
                _isPasswordVisible = !_isPasswordVisible;
              });
            },
          ),
          validator: _validatePassword,
          onSubmitted: (_) => _handleLogin(),
        ),
        
        const SizedBox(height: 16),
        
        // Remember me checkbox
        Row(
          children: [
            Checkbox(
              value: _rememberMe,
              onChanged: (value) {
                setState(() {
                  _rememberMe = value ?? false;
                });
              },
              activeColor: AppColors.primary,
            ),
            const Text('Ghi nhớ đăng nhập'),
          ],
        ),
      ],
    );
  }
  
  Widget _buildLoginButton() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const LoadingWidget(
            message: 'Đang đăng nhập...',
          );
        }
        
        return CustomButton(
          text: 'Đăng nhập',
          onPressed: _handleLogin,
          isFullWidth: true,
        );
      },
    );
  }
  
  Widget _buildForgotPassword() {
    return TextButton(
      onPressed: _handleForgotPassword,
      child: const Text('Quên mật khẩu?'),
    );
  }
  
  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.outline)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'HOẶC',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.outline)),
      ],
    );
  }
  
  Widget _buildSocialButtons() {
    return Column(
      children: [
        // Google login button
        CustomButton(
          text: 'Đăng nhập với Google',
          onPressed: _handleGoogleLogin,
          isFullWidth: true,
          variant: ButtonVariant.outlined,
          prefixIcon: Icons.g_mobiledata,
        ),
        
        const SizedBox(height: 12),
        
        // Facebook login button (nếu cần)
        // CustomButton(
        //   text: 'Đăng nhập với Facebook',
        //   onPressed: _handleFacebookLogin,
        //   isFullWidth: true,
        //   variant: ButtonVariant.outlined,
        //   prefixIcon: Icons.facebook,
        // ),
      ],
    );
  }
  
  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Chưa có tài khoản? ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        TextButton(
          onPressed: () => context.goToRegister(),
          child: const Text('Đăng ký ngay'),
        ),
      ],
    );
  }
  
  // Event handlers
  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    final authProvider = context.read<AuthProvider>();
    authProvider.clearError();
    
    final success = await authProvider.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    
    if (success) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: 'Đăng nhập thành công!',
          backgroundColor: AppColors.success,
        );
        context.goToHome();
      }
    } else {
      if (mounted && authProvider.errorMessage != null) {
        Fluttertoast.showToast(
          msg: authProvider.errorMessage!,
          backgroundColor: AppColors.error,
        );
      }
    }
  }
  
  void _handleGoogleLogin() async {
    final authProvider = context.read<AuthProvider>();
    
    // TODO: Implement Google Sign-In
    Fluttertoast.showToast(
      msg: 'Đăng nhập Google sẽ được bổ sung trong phiên bản tiếp theo',
      backgroundColor: AppColors.warning,
    );
    
    // final success = await authProvider.loginWithGoogle();
    // if (success && mounted) {
    //   context.goToHome();
    // }
  }
  
  void _handleForgotPassword() {
    if (_emailController.text.trim().isEmpty) {
      Fluttertoast.showToast(
        msg: 'Vui lòng nhập email để đặt lại mật khẩu',
        backgroundColor: AppColors.warning,
      );
      return;
    }
    
    _showForgotPasswordDialog();
  }
  
  void _showForgotPasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đặt lại mật khẩu'),
        content: Text(
          'Gửi email đặt lại mật khẩu đến:\n${_emailController.text.trim()}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              final authProvider = context.read<AuthProvider>();
              final success = await authProvider.resetPassword(
                _emailController.text.trim(),
              );
              
              if (success && mounted) {
                Fluttertoast.showToast(
                  msg: 'Email đặt lại mật khẩu đã được gửi',
                  backgroundColor: AppColors.success,
                );
              }
            },
            child: const Text('Gửi'),
          ),
        ],
      ),
    );
  }
  
  // Validators
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập email';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Định dạng email không hợp lệ';
    }
    
    return null;
  }
  
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }
    
    if (value.length < 6) {
      return 'Mật khẩu phải có ít nhất 6 ký tự';
    }
    
    return null;
  }
}