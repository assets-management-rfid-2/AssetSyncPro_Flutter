import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asset Sync Pro'),
      ),
      drawer: _buildDrawer(context), // Add the Drawer here
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Responsive Layout: Flexible and Expanded to adapt the size of the widgets
              Expanded(
                child: GridView.count(
                  crossAxisCount:
                      MediaQuery.of(context).size.width > 300 ? 3 : 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  padding: const EdgeInsets.all(8),
                  children: [
                    _buildFeatureCardWithImage(context, 'RFID Reader',
                        'assets/icons/rfid_icon.png', '/rfid'),
                    _buildFeatureCard(context, 'Barcode Scanner',
                        Icons.barcode_reader, '/barcode'),
                    _buildFeatureCard(
                        context, 'QR Scanner', Icons.qr_code, '/qrscanner'),
                    _buildFeatureCard(
                        context, 'NFC Reader', Icons.nfc, '/nfcreader'),
                    _buildFeatureCard(
                        context, 'Capture Asset', Icons.camera_alt, '/capture'),
                    _buildFeatureCard(
                        context, 'Export Data', Icons.file_download, '/export'),
                    _buildFeatureCard(
                        context, 'Sync Data', Icons.sync, '/sync'),
                    _buildFeatureCard(context, 'CRUD', Icons.edit, '/crud'),
                    _buildFeatureCard(
                        context, 'Contact Us', Icons.contact_mail, '/contact'),
                    _buildFeatureCard(context, 'Help', Icons.help, '/help'),
                    _buildFeatureCard(
                        context, 'About Us', Icons.info, '/about'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Method to build the drawer (flyout menu)
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          // Add a Drawer Header
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.orangeAccent,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Menu label
                const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(
                    height:
                        10), // Spacing between the Menu label and the new label

                // New label and image in a row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // New label (left of the icon)
                    const Expanded(
                      child: Text(
                        'Created By FTBP!', // Replace with your desired text
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    // Image (icon) to the right
                    Image.asset(
                      'assets/logos/tayseer_logo.png', // Replace with your image path
                      width: 60, // Adjust the width and height as needed
                      height: 60,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Add Drawer items (ListTiles)
          _buildDrawerItem(context, Icons.home, 'Home', '/'),
          _buildDrawerItemWithImage(
              context, 'assets/icons/rfid_icon.png', 'RFID Reader', '/rfid'),
          _buildDrawerItem(
              context, Icons.barcode_reader, 'Barcode Scanner', '/barcode'),
          _buildDrawerItem(context, Icons.qr_code, 'QR Scanner', '/qrscanner'),
          _buildDrawerItem(context, Icons.nfc, 'NFC Reader', '/nfcreader'),
          _buildDrawerItem(
              context, Icons.camera_alt, 'Capture Asset', '/capture'),
          _buildDrawerItem(
              context, Icons.file_download, 'Export Data', '/export'),
          _buildDrawerItem(context, Icons.sync, 'Sync Data', '/sync'),
          _buildDrawerItem(
              context, Icons.contact_mail, 'Contact Us', '/contact'),
          _buildDrawerItem(context, Icons.help, 'Help', '/help'),
          _buildDrawerItem(context, Icons.info, 'About Us', '/about'),
          // Add the Sign Out item here
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign Out'),
            onTap: () {
              // Close the drawer
              Navigator.pop(context);
              // Navigate to the login page
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItemWithImage(
      BuildContext context, String imagePath, String title, String route) {
    return ListTile(
      leading: Image.asset(
        imagePath,
        width: 24, // Adjust the size as needed
        height: 24, // Adjust the size as needed
      ),
      title: Text(title),
      onTap: () {
        // Close the drawer and navigate to the selected page
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
    );
  }

  // Method to build a drawer item
  Widget _buildDrawerItem(
      BuildContext context, IconData icon, String title, String route) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        // Close the drawer and navigate to the selected page
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
    );
  }

  // Method to build feature cards for the dashboard
  Widget _buildFeatureCard(
      BuildContext context, String title, IconData icon, String route) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 8,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: Colors.blue),
              const SizedBox(height: 10),
              Text(
                title,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCardWithImage(
      BuildContext context, String title, String imagePath, String route) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 8,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                imagePath,
                width: 40, // Adjust the size as needed
                height: 30, // Adjust the size as needed
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
