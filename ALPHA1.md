# Alpha 1
While the software will still be considered "Alpha" - the overarching goal of this release will be to build an installable, usable system that I can at least start using personally. 

## Inspiration And Repositories
### Ultramarine Linux
We can use Ultramarine Linux as an inspiration and how things are done: https://github.com/ultramarine-linux - as the following builds will simulate it in a lot of ways, especially using the Terra repository. Additionally - the approach of "everything you need, batteries included" is a philosiophy I want to incorperate. 
### Terra Repository
This repository actually has umbriel to track and build instead of from source - so is perfect to start with.
### Fedora Repo's
In addition to the Terra repo, please also by default have RPMFusion free and non-free enabled - similar to Terra. Additionally, flatpak installed with flathub available is ideal.
### Package Management
**Talk to user about this**

## Branding
### Colors, Wallpaper, Logo's, and other branding. 
There is a folder in this: Vorpal_Linux_Branding_Pack with more info. 
### Release Names
This is in the branding pack, but our Alpha release and will have the name: as well as number, starting with 1 and counting up each time we have a version up. 
Alpha will be tied to 0.0.x with x being the alpha release just counting up.
Beta will be 0.x.y - with x's counting up on major features and y being counting up on smaller fixes.
1st stable release will be
x.y.z, with Major Version updates being x, Feature changes being y, an hotfixes being z. 
Names will follow later.
### Plymouth
Plymouth should have our Icon, Vorpal Linux, and the release name and number and otherwise be on a black screen. This should cover boot and luks decrypt. 

## Installer
**Talk With User about this**

## Proper PAM - support fingerprint
I have had issues in the past with fingerprint support being difficult to work with. With, for example, Lockscreens waiting for the fingerprint to fail before allowing passwords, not allowing passwords, not having a proper polkit tool for gui fingerprint. I want PAM and Fingerprint security to be straightforward. 

## Toolbox
This may need to be a seperate repo, but a place for various tools to make configuration easier. The Toolbox can be empty for now, but, something to configure fingerprint, something to configure Monitors and resolution, etc. This can be a shell for now. 

## Security - Round 1
I woudl like to make sure the security isn't a nightmare. This will be an example of looking to Ultramarine to see what they do - implementing a safe firewall rule setup to begin with for example. 

## Roadmap and Documenation
Update Documentation readme etc. to match some of our new configurations that make sense. 
Roadmap:
1. Alpha will be done once the system feels complete - this is primarily up to me, but should include proper install, and gui-less ability for tooling..
2. Beta will be release for testing - and try to cover multiple test cases on laptops and desktops. Will also incorperate proper tooling update. This will also include a github site to introduce the system. 
3. First stable release will be ready once beta feels sufficiently tested. and we get better hardware for the build. 
