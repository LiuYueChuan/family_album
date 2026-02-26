import React from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createStackNavigator } from '@react-navigation/stack';
import { StatusBar } from 'expo-status-bar';
import { SafeAreaProvider } from 'react-native-safe-area-context';

import HomeScreen from './screens/HomeScreen';
import UploadScreen from './screens/UploadScreen';
import GalleryScreen from './screens/GalleryScreen';
import RemoteControlScreen from './screens/RemoteControlScreen';

const Stack = createStackNavigator();

export default function App() {
  return (
    <SafeAreaProvider>
      <NavigationContainer>
        <StatusBar style="auto" />
        <Stack.Navigator
          initialRouteName="Home"
          screenOptions={{
            headerStyle: { backgroundColor: '#FF6B6B' },
            headerTintColor: '#fff',
            headerTitleStyle: { fontWeight: 'bold' },
          }}
        >
          <Stack.Screen 
            name="Home" 
            component={HomeScreen} 
            options={{ title: '家庭相册' }}
          />
          <Stack.Screen 
            name="Upload" 
            component={UploadScreen} 
            options={{ title: '上传照片' }}
          />
          <Stack.Screen 
            name="Gallery" 
            component={GalleryScreen} 
            options={{ title: '照片库' }}
          />
          <Stack.Screen 
            name="RemoteControl" 
            component={RemoteControlScreen} 
            options={{ title: '远程协助' }}
          />
        </Stack.Navigator>
      </NavigationContainer>
    </SafeAreaProvider>
  );
}
