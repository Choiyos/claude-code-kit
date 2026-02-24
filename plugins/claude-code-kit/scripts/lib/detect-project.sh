#!/bin/bash
# Project marker detection library
# Usage: source detect-project.sh && detect_project "/path/to/file.ts"
# Output: "project_root:build_command" or empty string
#
# Walks up from the file's directory looking for project markers
# (package.json, Cargo.toml, go.mod, etc.) and returns the project root
# with its detected build command.

detect_project() {
  local file_path="$1"
  local dir
  dir="$(dirname "$file_path")"

  # Walk up directories looking for project markers
  while [ "$dir" != "/" ] && [ "$dir" != "." ]; do
    # Node.js / JavaScript / TypeScript
    if [ -f "$dir/package.json" ]; then
      local pm="npm"
      [ -f "$dir/pnpm-lock.yaml" ] && pm="pnpm"
      [ -f "$dir/yarn.lock" ] && pm="yarn"
      [ -f "$dir/bun.lockb" ] && pm="bun"

      local build_cmd=""
      if grep -q '"build"' "$dir/package.json" 2>/dev/null; then
        build_cmd="$pm run build"
      fi

      local tsc_cmd=""
      if [ -f "$dir/tsconfig.json" ]; then
        if [ -f "$dir/tsconfig.app.json" ]; then
          tsc_cmd="npx tsc --project tsconfig.app.json --noEmit"
        else
          tsc_cmd="npx tsc --noEmit"
        fi
      fi

      # Return build command if available, otherwise tsc
      if [ -n "$build_cmd" ]; then
        echo "$dir:$build_cmd"
      elif [ -n "$tsc_cmd" ]; then
        echo "$dir:$tsc_cmd"
      else
        echo "$dir:"
      fi
      return 0
    # Rust
    elif [ -f "$dir/Cargo.toml" ]; then
      echo "$dir:cargo build"
      return 0
    # Go
    elif [ -f "$dir/go.mod" ]; then
      echo "$dir:go build ./..."
      return 0
    # Python
    elif [ -f "$dir/pyproject.toml" ] || [ -f "$dir/setup.py" ]; then
      echo "$dir:"
      return 0
    # Java (Maven)
    elif [ -f "$dir/pom.xml" ]; then
      echo "$dir:mvn compile"
      return 0
    # Java/Kotlin (Gradle)
    elif [ -f "$dir/build.gradle" ] || [ -f "$dir/build.gradle.kts" ]; then
      echo "$dir:gradle build"
      return 0
    # C/C++ (Make)
    elif [ -f "$dir/Makefile" ] || [ -f "$dir/CMakeLists.txt" ]; then
      if [ -f "$dir/CMakeLists.txt" ]; then
        echo "$dir:cmake --build build"
      else
        echo "$dir:make"
      fi
      return 0
    # Ruby
    elif [ -f "$dir/Gemfile" ]; then
      echo "$dir:"
      return 0
    # .NET
    elif ls "$dir"/*.csproj 1>/dev/null 2>&1 || ls "$dir"/*.sln 1>/dev/null 2>&1; then
      echo "$dir:dotnet build"
      return 0
    fi

    dir="$(dirname "$dir")"
  done

  # No project marker found
  echo ""
}
