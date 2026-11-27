# First Flutter Project

**Name:** Olowoyo Erioluwa Gideon  
**Email:** [INSERT YOUR EMAIL HERE]  

**Demo Video Link:**  
https://youtu.be/3HuACILjNIU

## Setup & Error Documentation

While setting up Flutter and getting the app to run, I ran into a couple of errors and fixed them:

### 1. Permission Error When Starting
* **What went wrong:** When I first tried to run the app using the terminal, it crashed and said `Access to the path hash.txt is denied`.
* **How I fixed it:** This happened because my terminal was opening in a protected Windows system folder instead of my actual project folder. I fixed it by opening a new terminal directly inside my `first_flutter_project` folder and running the command from there instead.

### 2. Missing Download Files (NDK)
* **What went wrong:** When the app tried to build, it failed because it couldn't find a package called `ndk`. It tried to download it automatically in the background, but the background downloader crashed and threw an error code (`0xC0000409`).
* **How I fixed it:** Since the automatic download kept crashing, I opened Android Studio, went to the SDK Manager settings, and manually checked the box to install the exact NDK version it was looking for. Once it was manually installed, the app built perfectly.
