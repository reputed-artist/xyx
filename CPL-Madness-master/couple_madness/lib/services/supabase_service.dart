import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';

    class SupabaseService {
    static SupabaseService? _instance;
    static SupabaseService get instance => _instance ??= SupabaseService._();
    
    SupabaseService._();

    static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
    static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
    
    // Initialize Supabase - call this in main()
  static Future<void> initialize({required String url, required String anonKey}) async {
  if (url.isEmpty || anonKey.isEmpty) {
    throw Exception('Supabase URL and anonKey must be provided.');
  }
  await Supabase.initialize(
    url: url,
    anonKey: anonKey,
  );
}
    // Get Supabase client
    SupabaseClient get client => Supabase.instance.client;

    // ============================================================
    // Auth Methods
    // ============================================================

    /// Sign in with email & password
    Future<AuthResponse> signIn(String email, String password) async {
      return client.auth.signInWithPassword(email: email, password: password);
    }

    /// Sign up with email & password
    Future<AuthResponse> signUp(String email, String password) async {
      return client.auth.signUp(email: email, password: password);
    }

    /// Sign out
    Future<void> signOut() async {
      await client.auth.signOut();
    }

    /// Get current user
    User? get currentUser => client.auth.currentUser;

    /// Check if user is logged in
    bool get isLoggedIn => currentUser != null;

    // ============================================================
    // Profile Methods
    // ============================================================

    /// Create a new user profile after signup
    Future<UserProfile> createProfile({
      required String id,
      required String username,
      required String displayName,
      required String gender,
      required String password,
    }) async {
      final response = await client.from('user_profiles').insert({
        'id': id,
        'username': username,
        'full_name': displayName,
        'gender': gender,
        'password': password,
        'avatar_url': '',
        'background_picture_url': '',
        'status_line': '💕 Living our love story',
        'bio': '',
      }).select().single();

      return UserProfile.fromMap(response);
    }

    /// Get the current user's profile
    Future<UserProfile?> getCurrentProfile() async {
      final user = currentUser;
      debugPrint('🔍 Profile: currentUser = ${user?.id ?? "null"}');
      if (user == null) return null;

      try {
        final response = await client
            .from('user_profiles')
            .select()
            .eq('id', user.id)
            .single();

        debugPrint('✅ Profile: fetched profile = $response');
        return UserProfile.fromMap(response);
      } catch (e) {
        debugPrint('❌ Profile: error fetching = $e');
        return null;
      }
    }

    /// Get a profile by user ID
    Future<UserProfile?> getProfileById(String userId) async {
      try {
        final response = await client
            .from('user_profiles')
            .select()
            .eq('id', userId)
            .single();

        return UserProfile.fromMap(response);
      } catch (e) {
        return null;
      }
    }

    /// Update the current user's profile
    Future<UserProfile> updateProfile({
      String? displayName,
      String? username,
      String? gender,
      String? avatarUrl,
      String? backgroundPictureUrl,
      String? statusLine,
      String? bio,
    }) async {
      final user = currentUser;
      if (user == null) throw Exception('User not logged in');

      final Map<String, dynamic> updates = {};
      if (displayName != null) updates['full_name'] = displayName;
      if (username != null) updates['username'] = username;
      if (gender != null) updates['gender'] = gender;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
      if (backgroundPictureUrl != null) updates['background_picture_url'] = backgroundPictureUrl;
      if (statusLine != null) updates['status_line'] = statusLine;
      if (bio != null) updates['bio'] = bio;

      final response = await client
          .from('user_profiles')
          .update(updates)
          .eq('id', user.id)
          .select()
          .single();

      return UserProfile.fromMap(response);
    }

    /// Check if a username is already taken
    Future<bool> isUsernameTaken(String username) async {
      try {
        final response = await client
            .from('user_profiles')
            .select('id')
            .eq('username', username)
            .maybeSingle();

        return response != null;
      } catch (e) {
        return false;
      }
    }

    // ============================================================
    // Moment Methods
    // ============================================================

    /// Fetch moments for the current user (including partner's moments)
    Future<List<Map<String, dynamic>>> getMoments() async {
      final user = currentUser;
      if (user == null) return [];

      try {
        // Fetch moments where user_id = current user OR partner_id = current user
        final response = await client
            .from('moments')
            .select()
            .or('user_id.eq.${user.id},partner_id.eq.${user.id}')
            .order('created_at', ascending: false);

        return response;
      } catch (e) {
        debugPrint('Error fetching moments: $e');
        return [];
      }
    }

    /// Like/unlike a moment
    Future<void> toggleLike(String momentId, bool isLiked) async {
      await client.rpc(isLiked ? 'increment_heart' : 'decrement_heart', params: {
        'moment_id': momentId,
      });
    }

    // ============================================================
    // Daily Heart Methods
    // ============================================================

    /// Increment today's heart count for the current user
    /// Returns the new count for today
    Future<int> incrementDailyHeart() async {
      try {
        final result = await client.rpc('increment_daily_heart');
        return result as int;
      } catch (e) {
        debugPrint('Error incrementing daily heart: $e');
        return 0;
      }
    }

    /// Get today's heart count for the current user
    Future<int> getTodayHeartCount() async {
      try {
        final result = await client.rpc('get_today_heart_count');
        return result as int;
      } catch (e) {
        debugPrint('Error getting today heart count: $e');
        return 0;
      }
    }
    }
