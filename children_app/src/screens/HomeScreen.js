import React from 'react';
import { View, Text, StyleSheet, TouchableOpacity, Image } from 'react-native';
import Icon from 'react-native-vector-icons/MaterialCommunityIcons';

export default function HomeScreen({ navigation }) {
  return (
    <View style={styles.container}>
      <View style={styles.header}>
        <Image 
          source={{ uri: 'https://cdn-icons-png.flaticon.com/512/2991/2991112.png' }}
          style={styles.logo}
        />
        <Text style={styles.title}>家庭相册</Text>
        <Text style={styles.subtitle}>随时分享，随时陪伴</Text>
      </View>

      <View style={styles.buttonContainer}>
        <TouchableOpacity 
          style={[styles.button, styles.uploadButton]}
          onPress={() => navigation.navigate('Upload')}
        >
          <Icon name="camera-plus" size={40} color="#fff" />
          <Text style={styles.buttonText}>上传照片</Text>
          <Text style={styles.buttonSubtext}>分享给家里的老人</Text>
        </TouchableOpacity>

        <TouchableOpacity 
          style={[styles.button, styles.galleryButton]}
          onPress={() => navigation.navigate('Gallery')}
        >
          <Icon name="image-multiple" size={40} color="#fff" />
          <Text style={styles.buttonText}>查看照片</Text>
          <Text style={styles.buttonSubtext}>浏览已上传的照片</Text>
        </TouchableOpacity>

        <TouchableOpacity 
          style={[styles.button, styles.remoteButton]}
          onPress={() => navigation.navigate('RemoteControl')}
        >
          <Icon name="remote" size={40} color="#fff" />
          <Text style={styles.buttonText}>远程协助</Text>
          <Text style={styles.buttonSubtext}>帮助老人操作电视</Text>
        </TouchableOpacity>
      </View>

      <View style={styles.footer}>
        <Text style={styles.footerText}>让关爱跨越距离 💕</Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  header: {
    alignItems: 'center',
    paddingTop: 60,
    paddingBottom: 40,
  },
  logo: {
    width: 100,
    height: 100,
    marginBottom: 20,
  },
  title: {
    fontSize: 32,
    fontWeight: 'bold',
    color: '#333',
  },
  subtitle: {
    fontSize: 16,
    color: '#666',
    marginTop: 10,
  },
  buttonContainer: {
    flex: 1,
    paddingHorizontal: 30,
    justifyContent: 'center',
  },
  button: {
    borderRadius: 20,
    padding: 30,
    alignItems: 'center',
    marginBottom: 20,
    elevation: 5,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.25,
    shadowRadius: 3.84,
  },
  uploadButton: {
    backgroundColor: '#FF6B6B',
  },
  galleryButton: {
    backgroundColor: '#4ECDC4',
  },
  remoteButton: {
    backgroundColor: '#9B59B6',
  },
  buttonText: {
    color: '#fff',
    fontSize: 24,
    fontWeight: 'bold',
    marginTop: 10,
  },
  buttonSubtext: {
    color: '#fff',
    fontSize: 14,
    marginTop: 5,
    opacity: 0.9,
  },
  footer: {
    paddingBottom: 40,
    alignItems: 'center',
  },
  footerText: {
    fontSize: 16,
    color: '#999',
  },
});
