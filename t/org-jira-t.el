;;; org-jira-t.el --- ERT tests

;; Copyright (C) 2017 Matthew Carter <m@ahungry.com>
;;
;; Authors:
;; Matthew Carter <m@ahungry.com>
;;
;; Maintainer: Matthew Carter <m@ahungry.com>
;; URL: https://github.com/ahungry/org-jira
;; Version: 2.6.2
;; Keywords: ahungry jira org bug tracker
;; Package-Requires: ((emacs "24.5") (cl-lib "0.5") (request "0.2.0"))

;; This file is not part of GNU Emacs.

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see
;; <http://www.gnu.org/licenses/> or write to the Free Software
;; Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA
;; 02110-1301, USA.

;;; Commentary:

;; This tests the extension to org-mode for syncing issues with JIRA
;; issue servers.

;;; News:

;;;; Changes since 0.0.0:
;; - Add some basic tests

;;; Code:

(require 'org-jira)

(set-time-zone-rule t)

(ert-deftest org-jira-date-to-org-clock-test ()
  (should
   (string= "2017-01-01 Sun 00:00"
            (org-jira-date-to-org-clock "2017-01-01T00:00:00.000+0000")))
  (should
   (string= "2017-02-05 Sun 00:00"
            (org-jira-date-to-org-clock "2017-02-05T00:00:00.000+0000")))
  )

(ert-deftest org-jira-org-clock-to-date-test ()
  (should
   (string= "2017-01-01T00:00:00.000+0000"
            (org-jira-org-clock-to-date "2017-01-01 Sun 00:00")))
  )

(ert-deftest org-jira-time-stamp-to-org-clock-test ()
  (should
   (string= "2017-01-01 Sun 00:05"
            (org-jira-time-stamp-to-org-clock '(22632 18348))))
  )

(defvar org-jira-worklog-fixture-response
  '((startAt . 0)
    (maxResults . 2)
    (total . 2)
    (worklogs .
              [((self . "https://example.com/rest/api/2/issue/10402/worklog/10101")
                (author
                 (self . "https://example.com/rest/api/2/user?username=admin")
                 (name . "admin")
                 (key . "admin")
                 (accountId . "omitted")
                 (emailAddress . "m@example.com")
                 (avatarUrls
                  (48x48 . "https://avatar-cdn.atlassian.com/12345?s=48&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D48%26noRedirect%3Dtrue")
                  (24x24 . "https://avatar-cdn.atlassian.com/12345?s=24&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D24%26noRedirect%3Dtrue")
                  (16x16 . "https://avatar-cdn.atlassian.com/12345?s=16&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D16%26noRedirect%3Dtrue")
                  (32x32 . "https://avatar-cdn.atlassian.com/12345?s=32&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D32%26noRedirect%3Dtrue"))
                 (displayName . "Matthew Carter")
                 (active . t)
                 (timeZone . "America/New_York"))
                (updateAuthor
                 (self . "https://example.com/rest/api/2/user?username=admin")
                 (name . "admin")
                 (key . "admin")
                 (accountId . "omitted")
                 (emailAddress . "m@example.com")
                 (avatarUrls
                  (48x48 . "https://avatar-cdn.atlassian.com/12345?s=48&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D48%26noRedirect%3Dtrue")
                  (24x24 . "https://avatar-cdn.atlassian.com/12345?s=24&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D24%26noRedirect%3Dtrue")
                  (16x16 . "https://avatar-cdn.atlassian.com/12345?s=16&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D16%26noRedirect%3Dtrue")
                  (32x32 . "https://avatar-cdn.atlassian.com/12345?s=32&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D32%26noRedirect%3Dtrue"))
                 (displayName . "Matthew Carter")
                 (active . t)
                 (timeZone . "America/New_York"))
                (comment . "Some comment here")
                (created . "2017-02-27T23:47:04.261+0000")
                (updated . "2017-02-27T23:47:04.261+0000")
                (started . "2017-02-26T00:08:00.000+0000")
                (timeSpent . "1h")
                (timeSpentSeconds . 3600)
                (id . "10101")
                (issueId . "10402"))
               ((self . "https://example.com/rest/api/2/issue/10402/worklog/10200")
                (author
                 (self . "https://example.com/rest/api/2/user?username=admin")
                 (name . "admin")
                 (key . "admin")
                 (accountId . "omitted")
                 (emailAddress . "m@example.com")
                 (avatarUrls
                  (48x48 . "https://avatar-cdn.atlassian.com/12345?s=48&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D48%26noRedirect%3Dtrue")
                  (24x24 . "https://avatar-cdn.atlassian.com/12345?s=24&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D24%26noRedirect%3Dtrue")
                  (16x16 . "https://avatar-cdn.atlassian.com/12345?s=16&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D16%26noRedirect%3Dtrue")
                  (32x32 . "https://avatar-cdn.atlassian.com/12345?s=32&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D32%26noRedirect%3Dtrue"))
                 (displayName . "Matthew Carter")
                 (active . t)
                 (timeZone . "America/New_York"))
                (updateAuthor
                 (self . "https://example.com/rest/api/2/user?username=admin")
                 (name . "admin")
                 (key . "admin")
                 (accountId . "omitted")
                 (emailAddress . "m@example.com")
                 (avatarUrls
                  (48x48 . "https://avatar-cdn.atlassian.com/12345?s=48&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D48%26noRedirect%3Dtrue")
                  (24x24 . "https://avatar-cdn.atlassian.com/12345?s=24&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D24%26noRedirect%3Dtrue")
                  (16x16 . "https://avatar-cdn.atlassian.com/12345?s=16&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D16%26noRedirect%3Dtrue")
                  (32x32 . "https://avatar-cdn.atlassian.com/12345?s=32&d=https%3A%2F%2Fsecure.gravatar.com%2Favatar%2F12345%3Fd%3Dmm%26s%3D32%26noRedirect%3Dtrue"))
                 (displayName . "Matthew Carter")
                 (active . t)
                 (timeZone . "America/New_York"))
                (comment . "Add 32 minutes")
                (created . "2017-03-16T23:25:45.396+0000")
                (updated . "2017-03-16T23:25:45.396+0000")
                (started . "2017-03-16T22:25:00.000+0000")
                (timeSpent . "32m")
                (timeSpentSeconds . 1920)
                (id . "10200")
                (issueId . "10402"))]))
  "A sample response, as served from the #'jiralib-get-worklogs call.")

(ert-deftest org-jira-worklogs-to-org-clocks-test ()
  (let ((result (org-jira-worklogs-to-org-clocks
                 (cdr (assoc 'worklogs org-jira-worklog-fixture-response)))))
    (should
     (string= "2017-02-26 Sun 00:08"
              (caar result)))
    (should
     (string= "2017-02-26 Sun 01:08"
              (cadar result)))
    (should
     (string= "2017-03-16 Thu 22:25"
              (caadr result)))
    (should
     (string= "2017-03-16 Thu 22:57"
              (cadadr result)))
    ))

(ert-deftest org-jira-format-clock-test ()
    (should
     (string= "CLOCK: [2017-02-26 Sun 00:08]--[2017-02-26 Sun 01:08]"
              (org-jira-format-clock '("2017-02-26 Sun 00:08" "2017-02-26 Sun 01:08")))))

(ert-deftest org-jira-org-clock-to-jira-worklog-test ()
  (let ((result
         (org-jira-org-clock-to-jira-worklog
          "[2017-04-05 Wed 01:00]--[2017-04-05 Wed 01:46] =>  0:46"
          "  :id: 10101
  Success!
CLOCK:")))
    (should (string= "10101" (cdr (assoc 'worklog-id result))))
    (should (string= "Success!" (cdr (assoc 'comment result))))
    (should (string= "2017-04-05T01:00:00.000+0000" (cdr (assoc 'started result))))
    (should (= 2760.0 (cdr (assoc 'time-spent-seconds result))))
    ))

(ert-deftest org-jira-org-clock-to-jira-worklog-no-id-test ()
  (let ((result
         (org-jira-org-clock-to-jira-worklog
          "[2017-04-05 Wed 01:00]--[2017-04-05 Wed 01:46] =>  0:46"
          "My sweet comment!
CLOCK:")))
    (should (equal nil (cdr (assoc 'worklog-id result))))
    (should (string= "My sweet comment!" (cdr (assoc 'comment result))))
    (should (string= "2017-04-05T01:00:00.000+0000" (cdr (assoc 'started result))))
    (should (= 2760.0 (cdr (assoc 'time-spent-seconds result))))
    ))

(ert-deftest org-jira-sort-org-clocks-test ()
  (let* ((clocks '(("2017-02-26 Sun 00:08" "2017-02-26 Sun 01:08" "Some comment here" "10101")
                     ("2017-03-16 Thu 22:25" "2017-03-16 Thu 22:57" "Add 32 minutes" "10200"))
                   )
         (result (org-jira-sort-org-clocks clocks)))

    (should (string= "2017-03-16 Thu 22:25" (car (car result))))
    ))

;;  This test sort of sucks, as its just confirming we get back some strings.
(ert-deftest org-jira-decode-test ()
  (should (string= "" (org-jira-decode nil)))
  (should (string= "dog" (org-jira-decode "dog"))))

(ert-deftest org-jira-t-description-round-trip-stable ()
  "Rendering a description into org and reading it back must not grow indentation."
  (let ((desc "first line\n  indented code\nthird line\n"))
    (dotimes (_ 3)
      (let* ((rendered (replace-regexp-in-string "^" "  " desc))
             ;; Mirrors what `org-jira-get-issue-val-from-org' returns for description.
             (from-org (org-trim rendered)))
        (setq desc (org-jira--unindent-description from-org))))
    (should (string= "first line\n  indented code\nthird line" desc))))

(ert-deftest org-jira-t-get-org-priority-string ()
  (let ((org-jira-priority-to-org-priority-omit-default-priority nil)
        (org-default-priority ?B))
    (should (string= "[#B] " (org-jira-get-org-priority-string ?B)))
    (setq org-jira-priority-to-org-priority-omit-default-priority t)
    (should (string= "" (org-jira-get-org-priority-string ?B)))
    (should (string= "" (org-jira-get-org-priority-string nil)))
    )
  )

(ert-deftest org-jira-t-strip-priority-tags ()
  (should (string= "good and clean" (org-jira-strip-priority-tags "[#C] good and clean")))
  (should (string= "food and clean" (org-jira-strip-priority-tags "  [#C] [#D] food and clean ")))
  )

(ert-deftest org-jira-t-epic-key-at-point ()
  (with-temp-buffer
    (org-mode)
    (insert "* PROJ\n"
            "** TODO Big initiative\n"
            ":PROPERTIES:\n:ID: PROJ-1\n:type: Epic\n:END:\n"
            "some notes\n"
            "** TODO Story\n"
            ":PROPERTIES:\n:ID: PROJ-2\n:type: Story\n:END:\n")
    (goto-char (point-min))
    (search-forward "some notes")
    (should (string= "PROJ-1" (org-jira-epic-key-at-point)))
    (goto-char (point-min))
    (search-forward "Story")
    (should (null (org-jira-epic-key-at-point)))))

(defvar org-jira-t--link-issue
  '((fields . ((issuelinks
                . (((id . "1")
                    (type . ((name . "Blocks") (inward . "is blocked by") (outward . "blocks")))
                    (inwardIssue . ((key . "PROJ-9"))))
                   ((id . "2")
                    (type . ((name . "Relates") (inward . "relates to") (outward . "relates to")))
                    (outwardIssue . ((key . "PROJ-7"))))
                   ((id . "3")
                    (type . ((name . "Blocks") (inward . "is blocked by") (outward . "blocks")))
                    (outwardIssue . ((key . "PROJ-5")))))))))
  "Minimal issue JSON: a link where we are blocked by PROJ-9, a Relates link to
PROJ-7, and a link where we block PROJ-5 (which must be ignored).")

(ert-deftest org-jira-t-sdk-link-entries ()
  (should (equal '((blocked-by "PROJ-9" "1") (related-to "PROJ-7" "2"))
                 (org-jira-sdk-link-entries org-jira-t--link-issue)))
  (should (string= "[jira:PROJ-9]" (org-jira-sdk-link-key-string org-jira-t--link-issue 'blocked-by)))
  (should (string= "[jira:PROJ-7]" (org-jira-sdk-link-key-string org-jira-t--link-issue 'related-to)))
  (should (null (org-jira-sdk-link-key-string '((fields . ((issuelinks . nil)))) 'blocked-by))))

(ert-deftest org-jira-t-sdk-link-entries-vector-json ()
  ;; The real JSON parser yields vectors for arrays; links must still be read.
  (let ((issue (copy-tree org-jira-t--link-issue)))
    (setcdr (assq 'issuelinks (cdr (assq 'fields issue)))
            (vconcat (cdr (assq 'issuelinks (cdr (assq 'fields issue))))))
    (should (equal '((blocked-by "PROJ-9" "1") (related-to "PROJ-7" "2"))
                   (org-jira-sdk-link-entries issue)))))

(ert-deftest org-jira-t-parse-key-list ()
  (should (equal '("PROJ-1" "PROJ-22") (org-jira-parse-key-list "proj-1, PROJ-22 ,")))
  (should (equal '("PROJ-1" "PROJ-22") (org-jira-parse-key-list "[jira:PROJ-1], [jira:proj-22]")))
  (should (null (org-jira-parse-key-list "")))
  (should (null (org-jira-parse-key-list nil))))

(ert-deftest org-jira-t-sync-link-kind ()
  (let (created deleted)
    (cl-letf (((symbol-function 'jiralib-create-issue-link)
               (lambda (type inward outward) (push (list type inward outward) created)))
              ((symbol-function 'jiralib-delete-issue-link)
               (lambda (id) (push id deleted))))
      ;; Heading wants PROJ-9 and PROJ-4 blocking us; remote has PROJ-9 (link 1) only.
      (org-jira--sync-link-kind '((blocked-by "PROJ-9" "1")) 'blocked-by
                                '("PROJ-9" "PROJ-4") "PROJ-1" "Blocks")
      (should (equal '(("Blocks" "PROJ-4" "PROJ-1")) created))
      (should (null deleted))
      ;; Heading wants nothing; remote link 1 must go.
      (setq created nil)
      (org-jira--sync-link-kind '((blocked-by "PROJ-9" "1")) 'blocked-by nil "PROJ-1" "Blocks")
      (should (equal '("1") deleted))
      (should (null created))
      ;; Absent property: touch nothing.
      (setq deleted nil)
      (org-jira--sync-link-kind '((blocked-by "PROJ-9" "1")) 'blocked-by 'absent "PROJ-1" "Blocks")
      (should (null deleted))
      (should (null created)))))

(ert-deftest org-jira-t-parse-parent-key ()
  (should (string= "EPIC-12" (org-jira-parse-parent-key "[jira:EPIC-12]")))
  (should (string= "EPIC-12" (org-jira-parse-parent-key "EPIC-12")))
  (should (null (org-jira-parse-parent-key "")))
  (should (null (org-jira-parse-parent-key nil)))
  )


(provide 'org-jira-t)
;;; org-jira-t.el ends here
