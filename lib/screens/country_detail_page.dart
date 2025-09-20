import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/country.dart';

class CountryDetailPage extends StatelessWidget {
  final Country country;

  const CountryDetailPage({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(country.name),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bandera y emoji
            _buildFlagSection(),
            const SizedBox(height: 24),
            
            // Información básica
            _buildInfoSection(),
            const SizedBox(height: 24),
            
            // Información geográfica
            _buildGeographySection(),
            const SizedBox(height: 24),
            
            // Información demográfica
            _buildDemographicsSection(),
            const SizedBox(height: 24),
            
            // Monedas e idiomas
            _buildCultureSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildFlagSection() {
    return Card(
      elevation: 4,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue[50]!, Colors.blue[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            if (country.flag.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: country.flag,
                  width: 200,
                  height: 120,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 200,
                    height: 120,
                    color: Colors.grey[300],
                    child: const Icon(Icons.flag, size: 50),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 200,
                    height: 120,
                    color: Colors.grey[300],
                    child: Text(
                      country.flagEmoji,
                      style: const TextStyle(fontSize: 80),
                    ),
                  ),
                ),
              )
            else
              Container(
                width: 200,
                height: 120,
                color: Colors.grey[300],
                child: Text(
                  country.flagEmoji,
                  style: const TextStyle(fontSize: 80),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              country.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            if (country.cca3.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Código: ${country.cca3}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return _buildSection(
      title: 'Información Básica',
      icon: Icons.info_outline,
      children: [
        _buildInfoRow('Capital', country.capital, Icons.location_city),
        _buildInfoRow('Región', country.region, Icons.public),
        _buildInfoRow('Subregión', country.subregion, Icons.map),
        _buildInfoRow('Población', country.formattedPopulation, Icons.people),
      ],
    );
  }

  Widget _buildGeographySection() {
    return _buildSection(
      title: 'Geografía',
      icon: Icons.map,
      children: [
        if (country.latlng != null && country.latlng!.length == 2) ...[
          _buildInfoRow(
            'Coordenadas',
            '${country.latlng![0].toStringAsFixed(2)}, ${country.latlng![1].toStringAsFixed(2)}',
            Icons.my_location,
          ),
        ],
      ],
    );
  }

  Widget _buildDemographicsSection() {
    return _buildSection(
      title: 'Demografía',
      icon: Icons.people_outline,
      children: [
        _buildInfoRow(
          'Población',
          '${country.population.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} habitantes',
          Icons.people,
        ),
        _buildInfoRow(
          'Población (formato corto)',
          country.formattedPopulation,
          Icons.short_text,
        ),
      ],
    );
  }

  Widget _buildCultureSection() {
    return Column(
      children: [
        if (country.currencies.isNotEmpty)
          _buildSection(
            title: 'Monedas',
            icon: Icons.attach_money,
            children: country.currencies.map((currency) => 
              _buildInfoRow('Moneda', currency, Icons.monetization_on)
            ).toList(),
          ),
        if (country.currencies.isNotEmpty && country.languages.isNotEmpty)
          const SizedBox(height: 16),
        if (country.languages.isNotEmpty)
          _buildSection(
            title: 'Idiomas',
            icon: Icons.language,
            children: country.languages.map((language) => 
              _buildInfoRow('Idioma', language, Icons.translate)
            ).toList(),
          ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}
