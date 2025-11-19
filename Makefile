.PHONY: project build run clean

project:
	bazel run //:xcodeproj

build:
	bazel build //App:App

run:
	bazel run //App:App

clean:
	bazel clean
