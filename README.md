<div align="center">

![title](.mdata/title.svg)
<p>
Dylan Baumann, Sebastian Wiedemann
</p>
</div>


[[_TOC_]]


Welcome to the HWMod assignment repository.


# Course Overview

Throughout the semester you will find the homework for all three chapters in here.
The tasks of each homework are designed to challenge your understanding of VHDL and hardware description and enhance your problem-solving skills.
The work you do here will directly prepare you for the Digital Design and Computer Architecture (DDCA) lab next semester.


# Collaboration Policy

Please keep in mind that the main purpose of the homework is to give you the opportunity to **practice** programming in VHDL and describing hardware.
The skills you will gain by doing the tasks are vital for the Digital Design and Computer Architecture (DDCA) lab.
It is therefore in your best interest to try to solve the tasks yourself.
Of course, it is allowed (and even encouraged) to talk to your colleagues, discuss ideas, and to seek assistance from LLMs while working on solutions.
However, keep in mind that during the presentation of your submission, you will only have access to your submission and you thus will have to rely solely on your own knowledge and understanding.

Be aware that we will check for plagiarism across all submissions (not only from this year).
Cheating, of any kind, will lead to a negative grade on the course (irrespective of points you might have achieved already).
This also applies to the exercise sessions and the final exam.
See the [Plagiarism Policy](https://www.tuwien.at/mwbw/im/ao/lehre/abschlussarbeiten/plagiarismus) of TU Wien for more details.


# Structure of this Repository

The root directory of this repository contains the following subfolders

- `lib`: Here we store library modules and packages that will be used throughout the course. **Don't make any changes here.**
- `util`: This folder contains Makefile templates, used to build and simulate your code. **Don't make any changes here.**
- `chapterX`: The tasks for each chapter `X` are located in here. Your own code (i.e., your solutions) also goes here.
- `demos`: The examples we present during the demonstration sessions can be found in here.

# First Steps

## Clone the Repository
Be sure to use `git` to clone **your fork** of this repository (i.e., do not clone the main assignment repository).
In particular , **do not** just download it as an archive, as we will push updates and collect your solutions from your fork for submission and testing.
Furthermore, we highly recommend you to configure an SSH key for your repository, as it will make working with it much more pleasant (no need to type in your password all the time).

## Retrieve your TILab Account
To retrieve your TILab account go to [password.tilab.tuwien.ac.at](https://password.tilab.tuwien.ac.at) and login with your TISS credentials.
Should you forget your TILab password, you can also reset it using this site.
Note that the usernames for Hardware Modeling start with the letter `m`.

## TU VPN
As of the summer semester 2026, due to the cyber incident, accessing the TILab via SSH is only possible while you are in the TU network. This means you either have to be *somewhere* on campus with a network connection (Eduroam also works), or you need to be connected to the TU Wien's VPN.
Hence, we highly recommend setting up access to the VPN as otherwise you will not be able to work from anywhere als than the TU Wien.


### Two Factor Authentication (2FA)
Before you can access the VPN, you must configure your TU account tu use 2FA. In case you did not already do this, you can find instructions for doing this [here](https://colab.tuwien.ac.at/spaces/SVCSP/pages/132351032/Anleitung+Zwei-Faktor-Authentifizierung+2FA).

### Connecting to VPN
For setting up the VPN client follow the instructions [here](https://colab.tuwien.ac.at/spaces/SVCSP/pages/141888133/Anleitungen+TUvpn).
We recommend using the *Cisco Secure Client* as it works in the provided VM (which you do not have yet).
After you successfully set up the VPN client, you can connect to the TILab via SSH while you are connected to the VPN.
For the VM: In case you installed the Cisco Secure Client and prefer starting it via the CLI rather than the system menu, you can run this command to add an alias to your Bash configuration, enabling you to simply run `secureclient`:

```
echo 'alias secureclient="gtk-launch com.cisco.secureclient.gui"' >> .bashrc
```

## Download the VM
If you want to work on your own computer, we recommend downloading our (Virtual Box) VM image from the TILab server.
To do that you can either go to the TILab and copy the image to an USB stick or use `scp`.
**Important**: To use `scp` you either need to be on campus and connected to the TU Wien network (or eduroam), or inside the TU Wien's VPN on your own device. Hence, to use `scp` from home you first need to set up VPN on your device as shown above (and then once you got it in the VM).

```bash
scp USERNAME@ssh.tilab.tuwien.ac.at:/opt/eda/vm/ECS-EDA-Tools-VM.tar.xz .
```

`USERNAME` is your TILab username you got in the previous step.

To extract the archive use the following command (under Windows you can use e.g., [7-zip](https://7-zip.org/).):

```bash
tar -xf ECS-EDA-Tools-VM.tar.xz
```

The root/user password for the VM is `ecseda`.
You can change it using the `passwd` command.

On a Linux host system the VM can also be used with libvirt-based tools, like [GNOME Boxes](https://apps.gnome.org/Boxes/) or [virt-manager](https://virt-manager.org/).
For older versions of GNOME Boxes it might be necessary to first convert the virtual disk image (`ECS-EDA-Tools.vdi`) to a different format:

```bash
qemu-img convert -f vdi -O qcow2 ECS-EDA-Tools.vdi ECS-EDA-Tools.qcow2
```

# Submission and Testing

Submitting your tasks happens via your fork of the assignment project.
To submit a particular state of your code, Git commit and push every change you made and create a tag pointing to the commit.
Note that tags **must be pushed explicitly** and that we will always consider the **most-recent** tag to be your current submission.

```bash
# Create a tag for testing (also works for submission)
git tag TASK1,TASK2,TASK3,...

# For submission only
git tag TAG

# See the latest tag (by date)
git tag --sort=creatordate | tail -n 1

# Push the tag – REQUIRED, otherwise we cannot see it!
git push origin TAG_NAME
```


# Chapter Overview
In the table below you can find an overview over all currently available tasks.
Clicking the link brings you to the task's assignment where you can find more information.

| Task | Points | Keywords (Topics) |
| ---- | ------ | -------------------------- |
| [creative](chapter1/creative/task.md) | 1 | vhdldraw, control flow |
| [illusions_c](chapter1/illusions_c/task.md) | 1 | control flow, math_real, vhdldraw |
| [hamming](chapter1/hamming/task.md) | 1 | behavioral modeling, concurrent statements, exhaustive testing |
| [alu_tb](chapter1/alu_tb/task.md) | 1 | numeric_std, testbench, verification |
| [structural_addsub](chapter1/structural_addsub/task.md) | 2 | structural modeling, combinational logic, testbench |
| [bin2dec_tb](chapter1/bin2dec_tb/task.md) | 2 | unconstrained types, testbench, generics, hardware vs. software |
| [sn7485_tb](chapter1/sn7485_tb/task.md) | 2 | datasheet, testbench, exhaustive testing, verification, structural modeling |



# Library Core Overview
In the table below you can find an overview over all currently available library cores.
Clicking the link brings you to the core's documentation where you can find more information.
Feel free to use them in your designs as you see fit (you might have to include them in the respective task's Makefile though).

| Library Core | Package Documentation |
|-|-|
| Mathematical Support Package | [math](lib/math/doc.md) |
| On-Chip Memory Package | [mem](lib/mem/doc.md) |
| Synchronizer Package | [sync](lib/sync/doc.md) |
| Seven-Segment Display Package | [ssd](lib/ssd/doc.md) |
| Top Module | [top](lib/top/doc.md) |
| VHDLDraw Package | [vhdldraw](lib/vhdldraw/doc.md) |

