# frozen_string_literal: true

# Link a file to a Ruby object
class FileObject
  def initialize(file)
    raise ArgumentError, "#{file} is not a file; you must use a file." if File.directory? file

    @file = file
  end

  # Check if the file exists and is a file
  def exists?
    File.file? @file
  end

  alias is_a_file? exists?

  # This is more nuanced than just checking with File.zero? —
  # it also checks if the file is just whitespace.
  def empty?
    return true if File.zero? @file

    contents = File.read @file
    contents.strip.empty?
  end

  alias blank? empty?

  # Check if the file is not empty; check if the empty? method returns false.
  def isnt_empty?
    !empty?
  rescue Errno::ENOENT
    false
  end

  alias present? isnt_empty?

  # The contents — as a string — of the file.
  # Note that this returns a blank string ("") if the file is empty;
  # if that's problematic, remember to call either empty? or isnt_empty?.
  #
  # You can also pass in an argument, up_to, to read up to n lines — not bytes, not characters.
  # To read a file up to line 96:
  #   file.contents up_to_line: 96
  def contents(up_to_line: nil)
    return File.read @file if up_to_line.nil?

    all_lines = File.readlines @file
    all_lines[0..up_to_line].join
  end

  # The contents — as an array of lines — of the file.
  # Like with contents, this returns an empty array if the file is empty.
  def lines
    File.readlines @file
  end

  # The number of lines in the file
  # You can also exclude blank lines if you only care about lines with text on them.
  def line_count(excluding_blank: false)
    rough_count = lines.count
    return rough_count unless excluding_blank

    empty_line_count = lines.count { |line| line.strip.empty? }
    rough_count - empty_line_count
  end

  # Check if a value is in the file —
  # much better than reading the file into a string
  # and then running .include? on that. (even though that's what this method does)
  def include?(value)
    contents.include? value
  end

  alias has? include?
  alias contains? include?

  # Append text to the end of the file
  def append(text)
    File.open(@file, 'a') { |f| f.write(text) }
  end

  # Add text to the top of the file
  def add_to_top(text)
    File.open(@file, 'w') { |f| f.write(text + "\n" + contents) }
  end

  # Delete all text in the file
  def clear
    File.truncate @file, 0
  end

  alias wipe clear
  alias empty clear

  # Truncate the file to a certain number of bytes
  def truncate(to:)
    File.truncate @file, to
  end

  def name = File.basename @file
  alias basename name # This is only fair since we use the File.basename method under the hood.

  def extension = File.extname(@file)
  alias extname extension # Same here; we use the File.extname method

  # Return the complete extension — for multiple extensions like .tar.gz
  def complete_extension
    path = name
    # Just return the normal extension if there's only one dot
    if path.count('.') <= 1 then extension else path.split('.').last end
  end
  alias all_extensions complete_extension

  def size = File.size @file

  def modified_at = File.mtime @file
  alias mtime modified_at

  # Write unless the file exists
  def write(text)  = File.write(@file, text) unless File.exist? @file
  # Overwrites
  def write!(text) = File.write(@file, text)

  def each_line(&block) = File.foreach(@file, &block)
  def delete            = File.delete @file
end
