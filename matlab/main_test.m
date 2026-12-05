
clear variables
addpath(genpath('src_matlab'));
clc;close all;

n = 10;
k = 4;
Q = orthog(n, k);

see(Q, 1);
