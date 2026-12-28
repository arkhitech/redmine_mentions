require 'minitest/autorun'
require_relative '../lib/redmine_mentions/journal_patch'

class RedmineMentionsJournalPatchTest < Minitest::Test
  Member = Struct.new(:login, :type, :mail)

  def setup
    @short = Member.new('jony', 'User', 'short@example.com')
    @long = Member.new('jony.forester', 'User', 'long@example.com')
    @users = [@short, @long]
  end

  def recipients(notes, trigger = '@')
    RedmineMentions::JournalPatch.mentioned_users(notes, @users, trigger)
  end

  def test_dotted_login_is_independent_of_member_order
    assert_equal [@long], recipients('@jony.forester')
    @users.reverse!
    assert_equal [@long], recipients('@jony.forester')
  end

  def test_unknown_logins_do_not_notify_a_prefix
    assert_empty recipients('@jony.other @jony-other @jony@example.com @jonyXforester')
  end

  def test_sentence_punctuation_and_multiple_mentions
    assert_equal [@short, @long], recipients('Thanks @jony, please ask @jony.forester.')
    assert_equal [@short], recipients('Thanks @jony.')
  end

  def test_hyphenated_login_and_custom_trigger
    member = Member.new('jony-forester', 'User', 'other@example.com')
    @users << member
    assert_equal [member], recipients('#jony-forester @jony', '#')
  end

  def test_ignores_embedded_mentions_and_ineligible_members
    @users << Member.new('group', 'Group', 'group@example.com')
    @users << Member.new('silent', 'User', '')
    assert_empty recipients('name@jony @group @silent')
    @users.clear
    assert_empty recipients('@jony')
  end
end
