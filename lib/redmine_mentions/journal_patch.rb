module RedmineMentions
  module JournalPatch
    def self.mentioned_users(notes, users, trigger)
      by_login = {}
      users.each do |user|
        by_login[user.login] = user if user.type == 'User' && !user.mail.to_s.empty?
      end

      # Match the whole login before looking it up, so @jony cannot win
      # over @jony.forester just because it appears first in the project.
      notes.scan(/\B#{Regexp.escape(trigger)}([[:alnum:]_@.\-]+)/).map do |login,|
        # Prefer a literal login, then allow sentence-ending periods.
        by_login[login] || by_login[login.sub(/\.+\z/, '')]
      end.compact
    end

    def self.included(base)
      base.class_eval do
        after_create :send_mail

        def send_mail
          return unless journalized.is_a?(Issue) && notes.present?

          trigger = Setting.plugin_redmine_mentions['trigger']
          JournalPatch.mentioned_users(notes, journalized.project.users, trigger).each do |user|
            MentionMailer.notify_mentioning(journalized, self, user).deliver
          end
        end
      end
    end
  end
end
