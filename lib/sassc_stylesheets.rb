# frozen_string_literal: true

class SasscStylesheets
  def self.source_root
    Rails.root.join("app/assets/stylesheets")
  end

  def self.output_root
    Rails.root.join("app/assets/builds")
  end

  def self.compile
    FileUtils.mkdir_p(output_root)
    entrypoints.each { |source| compile_file(source) }
    remove_stale_outputs
    refresh_asset_cache
  end

  def self.compile_if_stale
    compile if stale?
  end

  def self.stale?
    return false if scss_files.empty? && compiled_files.empty?

    compiled_files.size != entrypoints.size || newest_source_mtime > oldest_output_mtime
  end

  def self.entrypoints
    scss_files.reject { |path| File.basename(path).start_with?("_") }
  end

  def self.scss_files
    Dir.glob(source_root.join("**/*.scss"))
  end

  def self.compiled_files
    Dir.glob(output_root.join("**/*.css"))
  end

  def self.compile_file(source)
    output = output_path_for(source)
    FileUtils.mkdir_p(File.dirname(output))
    File.write(output, engine_for(source).render)
  end

  def self.output_path_for(source)
    relative = Pathname.new(source).relative_path_from(source_root).sub_ext(".css")
    output_root.join(relative)
  end

  def self.engine_for(source)
    SassC::Engine.new(
      File.read(source),
      syntax: :scss,
      filename: source,
      load_paths: [ source_root.to_s ],
      style: Rails.env.production? ? :compressed : :expanded
    )
  end

  def self.remove_stale_outputs
    expected = entrypoints.map { |source| output_path_for(source).to_s }
    compiled_files.each { |path| File.delete(path) unless expected.include?(path) }
  end

  def self.newest_source_mtime
    scss_files.map { |path| File.mtime(path) }.max || Time.at(0)
  end

  def self.oldest_output_mtime
    paths = entrypoints.map { |source| output_path_for(source) }
    return Time.at(0) if paths.empty? || paths.any? { |path| !File.exist?(path) }

    paths.map { |path| File.mtime(path) }.min
  end

  def self.refresh_asset_cache
    load_path = Rails.application&.assets&.load_path
    load_path&.send(:clear_cache)
  end
end
