nasm MandelbrotAsm.asm -f win64 -o MandelbrotAsm.o
g++ PgeMandelbrotParallel.cpp MandelbrotAsm.o -g -Wall -fopenmp -std=c++17 -O3 -luser32 -lgdi32 -lopengl32 -lgdiplus -lShlwapi -ldwmapi -lstdc++fs -ltbb12 -o PgeMandelbrotParallel.exe
