# Omo, It's Time to Build: Flutter UI Crash Course

If you want to actually make your app look good instead of just saying "Hello World," you need to master these core things: Images, Spacing, Positioning, Backgrounds, and Moving between pages. 

Here is the absolute simplest way to do all of them.

---

## 1. Adding Images 🖼️

You can add images from the internet or from your computer. The internet way is much faster for prototyping.

**From the Internet (Easiest):**
Just drop this widget anywhere inside your `Column` or `Container`:
```dart
Image.network(
  'https://fastly.picsum.photos/id/237/200/300.jpg',
  height: 200,
  width: 200,
  fit: BoxFit.cover,
),
```

**From your PC (Local Assets):**
1. Create a folder named `assets` in your project folder.
2. Put your image in there (e.g., `assets/my_pic.png`).
3. Open `pubspec.yaml`, scroll down to the `assets:` section, uncomment it, and add your image:
```yaml
  assets:
    - assets/my_pic.png
```
4. Use it in your code like this:
```dart
Image.asset('assets/my_pic.png', height: 200),
```

---

## 2. Adding a Background Image 🌌

If you want an image to cover the entire background of your page, you don't use the regular `Image` widget. Instead, you wrap everything inside a `Container` and use `BoxDecoration`.

Replace your `Scaffold`'s body with this:
```dart
body: Container(
  // This decoration paints the background image
  decoration: const BoxDecoration(
    image: DecorationImage(
      image: NetworkImage('https://fastly.picsum.photos/id/1015/800/800.jpg'),
      fit: BoxFit.cover, // This makes the image stretch to fill the whole screen
    ),
  ),
  // Everything inside 'child' will sit on top of the background image!
  child: Center(
    child: Text(
      'I am floating on a background!',
      style: TextStyle(fontSize: 24, color: Colors.white),
    ),
  ),
),
```

---

## 3. Spacing 📏

Don't overcomplicate this. If you need space between two things, just shove a box between them.

**Vertical Space (up and down):**
```dart
Text('First thing'),
const SizedBox(height: 20), // Adds 20 pixels of empty space
Text('Second thing'),
```

**Horizontal Space (left and right):**
```dart
Text('Left'),
const SizedBox(width: 20), // Adds 20 pixels of empty space
Text('Right'),
```

**Padding (Space around the inside of a box):**
Wrap your widget in `Padding`. In VS Code, click on your widget, press `Ctrl + .`, and select "Wrap with Padding".
```dart
Padding(
  padding: const EdgeInsets.all(16.0), // 16 pixels of space on all 4 sides
  child: Text('I have room to breathe'),
)
```

---

## 4. Positioning 📍

Flutter builds UIs exactly like stacking Lego blocks. You either stack them top-to-bottom or side-by-side.

**Top-to-Bottom (Column):**
```dart
Column(
  mainAxisAlignment: MainAxisAlignment.center, // Centers everything vertically
  crossAxisAlignment: CrossAxisAlignment.center, // Centers everything horizontally
  children: [
    Text('Top block'),
    Text('Middle block'),
    Text('Bottom block'),
  ],
)
```

**Side-by-Side (Row):**
```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pushes them to the edges
  children: [
    Text('Left block'),
    Text('Right block'),
  ],
)
```

**Dead Center:**
If you want something exactly in the middle of the screen, just wrap it in a `Center` widget.
```dart
Center(
  child: Text('I am the center of attention'),
)
```

---

## 5. Adding New Pages (Navigation) 🚪

To move to a new page, you need two things: The new page itself, and a button to get there.

**Step 1: Create the new page**
At the very bottom of your `main.dart` file, paste this to create a whole new screen:
```dart
class SecondPage extends StatelessWidget {
  const SecondPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page 2')),
      body: const Center(
        child: Text('Welcome to the new page!'),
      ),
    );
  }
}
```

**Step 2: Add a button to go there**
Put this button on your first page. When you click it, it pushes the `SecondPage` onto the screen.
```dart
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SecondPage()),
    );
  },
  child: const Text('Go to Page 2'),
)
```
*(To go back, you don't even need code. Flutter automatically adds a back button in the AppBar for you!)*
