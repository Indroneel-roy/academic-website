# Skips external posts (e.g. from the Medium RSS feed) whose URL is listed under
# `external_posts_exclude` in _config.yml. Query strings are ignored when matching.
#
# al_ext_posts has no exclude option of its own, so this wraps its
# create_document method instead of removing posts after the fact; that way the
# post never reaches the blog list, archives, feed, or search index.
module ExternalPostsExclude
  def create_document(site, source_name, url, content, src = {})
    excluded = Array(site.config['external_posts_exclude']).map { |u| normalize(u) }
    return if excluded.include?(normalize(url))

    super
  end

  private

  def normalize(url)
    url.to_s.split('?').first.to_s.chomp('/')
  end
end

# Local _plugins can load before gem plugins, so attach just before generators run.
Jekyll::Hooks.register :site, :post_read do |_site|
  if defined?(AlExtPosts::ExternalPostsGenerator)
    unless AlExtPosts::ExternalPostsGenerator.ancestors.include?(ExternalPostsExclude)
      AlExtPosts::ExternalPostsGenerator.prepend(ExternalPostsExclude)
    end
  else
    Jekyll.logger.warn('ExternalPostsExclude:', 'al_ext_posts is not loaded; external_posts_exclude has no effect.')
  end
end
