# frozen_string_literal: true

# Like FileObject, this links a Ruby object to a directory in the filesystem.
class DirectoryObject
  def initialize(directory)
    raise ArgumentError, "#{directory} is not a directory; you must use a directory." if File.file? directory

    @directory = directory
  end

  USELESS_PATHS = %w[. .. .DS_Store].freeze
  private_constant :USELESS_PATHS

  # Return a list of all files in a directory
  # You can optionally pass in recursive: true to recursively read the directory.
  # This automatically filters out useless paths.
  def files(recursive: false)
    pattern = if recursive then '**/*' else '*' end
    Dir.glob(pattern, File::FNM_DOTMATCH, base: @directory)
       .map { |name| File.join @directory, name }
       .select { |path| File.file? path }
       .reject { |entry| USELESS_PATHS.include? entry }
  end

  # Return a list of all paths (files or directories) in a directory
  # This automatically filters out useless paths.
  def paths
    Dir.entries(@directory).reject { |entry| USELESS_PATHS.include? entry }
  end

  alias children paths
  alias entries paths
  alias contents paths

  # Return the size (size of paths) of the directory
  def size
    paths.size
  end

  # Check if the directory is empty;
  # a wrapper for Dir.empty?
  def empty?
    Dir.empty? @directory
  end

  def not_empty?
    !empty?
  end

  alias present? not_empty?

  # Check if the directory exists;
  # a wrapper for File.directory?
  def exists?
    File.directory? @directory
  end

  alias is_a_directory? exists?

  # Walk through a directory and call the block for each entry
  def walk(&block)
    entries = paths
    entries.each do |entry|
      next if USELESS_PATHS.include? entry

      block.call(entry)
    end
  end

  # For each file in the directory, call the block with the file name and contents
  def each_file_contents(&block)
    files.each do |file|
      block.call(file, File.read(file))
    end
  end

  # Like each_file_contents, but you get a FileObject to have fun with.
  def each_file_object(&block)
    files.each do |file|
      block.call(FileObject.new(file))
    end
  end

  # Pair files by extension
  def pair_by_extension
    files.group_by { |file| File.extname(file) }
  end

  def remove_children_by(&block)
    children.each do |child|
      File.delete(child) if block.call(child)
    end
  end

  # Search for a value across the entire directory recursively
  # If a value is found, true is returned.
  def any_files_include?(value)
    files.any? { |file| File.read(file).include? value }
  end

  # Search for a value across the entire directory recursively
  # If a value is found, the file name is returned.
  def search_across_files_for(value)
    files.each do |file|
      contents = File.read file
      return file if contents.include? value
    end
    false
  end

  # Check if a path is in this directory
  def include?(path)
    paths.include? path
  end

  alias has? include?
  alias member? include?
  alias contains? include?
end
