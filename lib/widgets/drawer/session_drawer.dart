import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/session_provider.dart';
import '../../pages/settings/settings_page.dart';
import 'session_item.dart';

class SessionDrawer extends StatelessWidget {
  const SessionDrawer({super.key});

  void _showDeleteConfirmDialog(
    BuildContext context,
    String sessionId,
    String title,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除会话'),
        content: Text('确定要删除会话"$title"吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<SessionProvider>(
                context,
                listen: false,
              ).deleteSession(sessionId);
              Navigator.pop(context);
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Consumer<SessionProvider>(
        builder: (context, sessionProvider, child) {
          sessionProvider.sortSessions();
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('+ New Chat'),
                onTap: () {
                  sessionProvider.createSession('新会话');
                  Navigator.pop(context);
                },
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '会话列表',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ),
              if (sessionProvider.sessions.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '暂无会话',
                    style: TextStyle(color: Theme.of(context).hintColor),
                  ),
                )
              else
                ...sessionProvider.sessions.map((session) {
                  final isSelected =
                      sessionProvider.currentSession?.id == session.id;
                  return SessionItem(
                    session: session,
                    isSelected: isSelected,
                    onTap: () {
                      sessionProvider.selectSession(session.id);
                      Navigator.pop(context);
                    },
                    onLongPress: () {
                      _showDeleteConfirmDialog(
                        context,
                        session.id,
                        session.title,
                      );
                    },
                  );
                }),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('设置'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsPage()),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
