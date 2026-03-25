import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/settings_provider.dart';
import '../../providers/weather_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _cityController = TextEditingController();

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Location section
              _buildSectionHeader(context, 'Ubicación', Icons.location_on),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.my_location, color: AppTheme.primaryGreen),
                      title: const Text('Usar mi ubicación'),
                      subtitle: const Text('Detectar automáticamente'),
                      trailing: IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () {
                          context.read<WeatherProvider>().loadWeatherByLocation();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Actualizando ubicación...')),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.location_city, color: AppTheme.primaryGreen),
                      title: const Text('Ciudad manual'),
                      subtitle: Text(
                        settings.city.isNotEmpty ? settings.city : 'No configurada',
                        style: TextStyle(
                          color: settings.city.isNotEmpty
                              ? AppTheme.primaryGreen
                              : Colors.grey,
                        ),
                      ),
                      trailing: const Icon(Icons.edit),
                      onTap: () => _showCityDialog(context, settings),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Sensitivity section
              _buildSectionHeader(context, 'Sensibilidad', Icons.tune),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sensibilidad a la lluvia'),
                          const SizedBox(height: 8),
                          SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'low', label: Text('Baja')),
                              ButtonSegment(value: 'medium', label: Text('Media')),
                              ButtonSegment(value: 'high', label: Text('Alta')),
                            ],
                            selected: {settings.rainSensitivity},
                            onSelectionChanged: (val) => settings.setRainSensitivity(val.first),
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return AppTheme.primaryGreen;
                                }
                                return null;
                              }),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _rainSensitivityDescription(settings.rainSensitivity),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sensibilidad al viento'),
                          const SizedBox(height: 8),
                          SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'low', label: Text('Baja')),
                              ButtonSegment(value: 'medium', label: Text('Media')),
                              ButtonSegment(value: 'high', label: Text('Alta')),
                            ],
                            selected: {settings.windSensitivity},
                            onSelectionChanged: (val) => settings.setWindSensitivity(val.first),
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return AppTheme.primaryGreen;
                                }
                                return null;
                              }),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _windSensitivityDescription(settings.windSensitivity),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Notifications & Appearance
              _buildSectionHeader(context, 'Preferencias', Icons.settings),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined, color: AppTheme.primaryGreen),
                      title: const Text('Notificaciones'),
                      subtitle: const Text('Alertas de días recomendados'),
                      value: settings.notificationsEnabled,
                      onChanged: (v) => settings.setNotificationsEnabled(v),
                      activeColor: AppTheme.primaryGreen,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined, color: AppTheme.primaryGreen),
                      title: const Text('Modo oscuro'),
                      subtitle: const Text('Cambiar el tema de la app'),
                      value: settings.darkMode,
                      onChanged: (v) => settings.setDarkMode(v),
                      activeColor: AppTheme.primaryGreen,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // About section
              _buildSectionHeader(context, 'Acerca de', Icons.info_outline),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.local_car_wash, color: AppTheme.primaryGreen),
                      title: const Text('Washly'),
                      subtitle: const Text('Versión 1.0.0'),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.cloud, color: Colors.grey),
                      title: Text('Datos meteorológicos'),
                      subtitle: Text('OpenWeatherMap API'),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.info_outline, color: Colors.grey),
                      title: Text('API Key'),
                      subtitle: Text('Configura tu clave en api_constants.dart'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryGreen),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
          ),
        ],
      ),
    );
  }

  String _rainSensitivityDescription(String sensitivity) {
    switch (sensitivity) {
      case 'low':
        return 'Umbral del 40%: apto para alta probabilidad de lluvia';
      case 'medium':
        return 'Umbral del 20%: configuración estándar recomendada';
      case 'high':
        return 'Umbral del 10%: solo recomienda con muy poca lluvia';
      default:
        return '';
    }
  }

  String _windSensitivityDescription(String sensitivity) {
    switch (sensitivity) {
      case 'low':
        return 'Umbral de 50 km/h: apto para viento moderado-fuerte';
      case 'medium':
        return 'Umbral de 30 km/h: configuración estándar recomendada';
      case 'high':
        return 'Umbral de 20 km/h: solo recomienda con poco viento';
      default:
        return '';
    }
  }

  void _showCityDialog(BuildContext context, SettingsProvider settings) {
    _cityController.text = settings.city;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cambiar ciudad'),
        content: TextField(
          controller: _cityController,
          decoration: const InputDecoration(
            labelText: 'Nombre de la ciudad',
            hintText: 'Ej: Madrid, Barcelona, México',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.location_city),
          ),
          textCapitalization: TextCapitalization.words,
          onSubmitted: (_) => _applyCity(context, settings),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => _applyCity(context, settings),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _applyCity(BuildContext context, SettingsProvider settings) {
    final city = _cityController.text.trim();
    if (city.isNotEmpty) {
      Navigator.pop(context);
      settings.setCity(city);
      context.read<WeatherProvider>().loadWeatherByCity(city);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cargando datos para $city...'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
    }
  }
}
