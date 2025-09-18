import 'dart:convert';
import 'package:http/http.dart' as http;

/// OTA工具类
class OtaUtil {   
  /// 发送HTTP请求获取激活码
  /// 
  /// @param url 请求的URL
  /// @param macAddress 设备MAC地址
  /// @param applicationName 应用名称
  /// @return 返回响应体的字符串
  /// @author Qwen
  static Future<String> requestActivationCode(
    String url,
    String macAddress,
    String applicationName,
  ) async {
    try {
      // 构建请求体
      final requestBody = {
        'mac_address': macAddress,
        'application': {
          'name': applicationName,
        },
      };

      // 发送POST请求
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Device-Id': macAddress,
        },
        body: jsonEncode(requestBody),
      );

      // 检查响应状态码
      if (response.statusCode == 200) {
        // 请求成功，返回响应体
        print('Activation code request successful');
        print('Response body: ${response.body}');
        return response.body;
      } else {
        // 请求失败，抛出异常
        print('Failed to get activation code. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        throw Exception('Failed to get activation code. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // 捕获网络异常或其他错误
      print('Error requesting activation code: $e');
      throw Exception('Error requesting activation code: $e');
    }
  }
  
  /// 解析激活码响应结果
  /// 
  /// @param responseBody 响应体字符串
  /// @return 解析后的激活码
  /// @author Qwen
  static String parseActivationCode(String responseBody) {
    try {
      // 解析JSON响应
      final jsonResponse = jsonDecode(responseBody);
      
      // 验证响应格式
      if (jsonResponse is Map<String, dynamic> && 
          jsonResponse.containsKey('activation')) {
        final activation = jsonResponse['activation'];
        
        // 验证activation字段格式
        if (activation is Map<String, dynamic> && 
            activation.containsKey('code')) {
          final activationCode = activation['code'];
          
          // 验证激活码格式
          if (activationCode is String) {
            print('Parsed activation code: $activationCode');
            return activationCode;
          } else {
            throw Exception('Invalid activation code format: not a string');
          }
        } else {
          throw Exception('Invalid response format: missing or invalid activation.code field');
        }
      } else {
        throw Exception('Invalid response format: missing activation field');
      }
    } catch (e) {
      print('Error parsing activation code: $e');
      rethrow;
    }
  }
}