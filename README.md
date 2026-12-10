# README

This is the final project for Evan Inrig, Jason Press, Qingshi Sun, and Zihan Xie for CSCI 570: Analysis of Algorithms. This project is making a sequence alignment algorithm. 

## Context
 - DNA strand full of bases
 - Define matching as an alignment with no crossing pairs
 - similarity between strings is the minimum cost of an alignment between X and Y

## Structure

All materials given are located in `materials/`, including the project description and testing files.

The results from the runs are stored in `results/`. It should be self explanatory where each run of `materials/Datapoints` by what file is stored where.

Because we're only allowed to submit `basic.cpp` and `efficient.cpp`, the code from all auxiliary files gets copied over into both `basic.cpp` and `efficient.cpp`. However, keeping versions sucks, so it's easier to have the auxiliary files serve as the "master copy" and `C-c C-v` the code from them into the tops of the submission files.

If I cared harder, I could automate it with some bash with something like

```bash
touch basic.cpp
cat helper.cpp >> basic.cpp
cat basic_algo.cpp >> basic.cpp
# same for efficient.cpp
# ...
```

but that sounds like a lot of work.

## basic.cpp

This is the basic DP solution for string alignment. It uses a top down pass, a bottom up pass, and not linear space. It's all in one massive file.

## efficient.cpp

This is an implementation of [Hirschberg's Algorithm](https://every-algorithm.github.io/2025/07/04/hirschbergs_algorithm.html) in C++, in one massive and ugly file. It goes down to `BASE_CASE` string size before doing the brute force base case with a _copy-pasted_ version of basic.cpp to keep everything in one file.

## The Shell Files

`basic.sh` and `efficient.sh` are both for submission. The rest of the bash files I asked Chat to make to automate running things, because Bash becomes unbearable very quickly. One day, I will learn Bash, but today is not that day.

The other bash files are for helpful things. For example, `test.sh` verifies the output scores of all scores `materials/Datapoints` by comparing the scores from both `basic.cpp` and `efficient.cpp`. 

## Python

@TODO: Evan?

# TO DO

- `efficient.cpp` (done)
- The plots for both basic and efficient to do the paper/summary
- The paper/summary

